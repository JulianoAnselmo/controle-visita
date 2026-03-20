import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../dados/repositorios/repositorio_clientes.dart';
import '../dominio/entidades/cliente.dart';
import '../dominio/entidades/registro_contato.dart';
import '../nucleo/servicos/servico_preferencias.dart';

final provedorClientes = ChangeNotifierProvider((ref) {
  final repositorio = ref.watch(repositorioClientesProvider);
  final preferencias = ref.watch(servicoPreferenciasProvider);
  return EstadoClientes(repositorio, preferencias);
});

class EstadoClientes extends ChangeNotifier {
  EstadoClientes(this._repositorio, this._preferencias) {
    recarregarCidades();

    _inscricao = _repositorio.observarClientes().listen((lista) {
      _clientes
        ..clear()
        ..addAll(lista);
      _sincronizarCidadesComClientes();
      notifyListeners();
    });
  }

  /// Recarrega cidades do SharedPreferences
  void recarregarCidades() {
    _cidadesCadastradas.clear();
    _cidadesCadastradas.addAll(_preferencias.obterCidades());
    _mesclarCidadesDosClientes();
    _ordenarCidadesCadastradas();
    notifyListeners();
  }

  final RepositorioClientes _repositorio;
  final ServicoPreferencias _preferencias;
  late final StreamSubscription<List<Cliente>> _inscricao;
  final List<Cliente> _clientes = [];
  final List<String> _cidadesCadastradas = [];
  String? _cidadeSelecionada;
  String _busca = '';

  List<Cliente> get clientes => List.unmodifiable(_clientes);
  List<String> get cidadesCadastradas => List.unmodifiable(_cidadesCadastradas);

  List<String> get cidadesDisponiveis {
    final cidades = <String>{
      ..._cidadesCadastradas,
      ..._clientes.map((c) => c.cidade),
    }.toList();

    cidades.sort();
    return cidades;
  }

  String? get cidadeSelecionada => _cidadeSelecionada;

  List<Cliente> get clientesFiltrados {
    final cidade = cidadeSelecionada;
    return _clientes.where((cliente) {
      final okCidade = cidade == null || cliente.cidade == cidade;
      final okBusca = _busca.isEmpty || cliente.combinaBusca(_busca);
      return okCidade && okBusca;
    }).toList();
  }

  int get totalAtrasados =>
      _clientes.where((c) => c.status == StatusContato.atrasado).length;
  int get totalHoje =>
      _clientes.where((c) => c.status == StatusContato.hoje).length;
  int get totalEmDia =>
      _clientes.where((c) => c.status == StatusContato.emDia).length;

  void selecionarCidade(String? cidade) {
    _cidadeSelecionada = cidade;
    notifyListeners();
  }

  Future<void> cadastrarCidade(String cidade) async {
    final valor = cidade.trim();
    if (valor.isEmpty) return;

    final existe = _cidadesCadastradas
        .any((item) => item.toLowerCase() == valor.toLowerCase());

    if (existe) return;

    _cidadesCadastradas.add(valor);
    _ordenarCidadesCadastradas();
    await _preferencias.salvarCidades(_cidadesCadastradas);
    notifyListeners();
  }

  Future<void> removerCidade(String cidade) async {
    _cidadesCadastradas.remove(cidade);
    if (_cidadeSelecionada == cidade) {
      _cidadeSelecionada = null;
    }
    await _preferencias.salvarCidades(_cidadesCadastradas);
    notifyListeners();
  }

  void definirBusca(String texto) {
    _busca = texto.toLowerCase();
    notifyListeners();
  }

  Cliente? obterPorId(String id) {
    for (final cliente in _clientes) {
      if (cliente.id == id) return cliente;
    }
    return null;
  }

  Future<void> adicionarCliente(Cliente cliente) async {
    await _repositorio.salvarCliente(cliente);
  }

  Future<void> atualizarCliente(Cliente cliente) async {
    await _repositorio.salvarCliente(cliente);
  }

  Future<void> excluirCliente(String idCliente) async {
    await _repositorio.removerCliente(idCliente);
  }

  /// Check rapido: marca como atendido com 1 toque (opcionalmente em data especifica)
  Future<void> marcarAtendido(
    String idCliente, {
    required TipoContato tipo,
    DateTime? data,
  }) async {
    await registrarContato(
      idCliente,
      tipo: tipo,
      resultado: ResultadoContato.atendeu,
      observacao: '',
      dataHora: data,
    );
  }

  /// Desfaz o check de uma data (remove registros daquela data desse cliente)
  Future<void> desmarcarAtendidoNaData(String idCliente, {DateTime? data}) async {
    final cliente = obterPorId(idCliente);
    if (cliente == null) return;

    final referencia = data ?? DateTime.now();
    final dataSemHora = DateTime(referencia.year, referencia.month, referencia.day);

    final registrosDoDia = cliente.historico.where((r) {
      final dataRegistro = DateTime(r.dataHora.year, r.dataHora.month, r.dataHora.day);
      return dataRegistro == dataSemHora && r.resultado == ResultadoContato.atendeu;
    }).toList();

    for (final registro in registrosDoDia) {
      await _repositorio.removerRegistro(registro.id);
    }
  }

  /// Check rapido: marca como nao respondeu com 1 toque
  Future<void> marcarNaoRespondeu(String idCliente, {DateTime? data}) async {
    await registrarContato(
      idCliente,
      tipo: TipoContato.whatsapp,
      resultado: ResultadoContato.naoRespondeu,
      observacao: '',
      dataHora: data,
    );
  }

  Future<void> registrarContato(
    String idCliente, {
    required TipoContato tipo,
    required ResultadoContato resultado,
    required String observacao,
    DateTime? dataHora,
  }) async {
    final cliente = obterPorId(idCliente);
    if (cliente == null) return;

    final registro = RegistroContato(
      id: const Uuid().v4(),
      idCliente: idCliente,
      tipo: tipo,
      resultado: resultado,
      dataHora: dataHora ?? DateTime.now(),
      observacao: observacao.isEmpty ? null : observacao,
    );

    final proximoContato = _calcularProximoContato(cliente);

    await _repositorio.salvarRegistro(registro);
    await _repositorio.salvarCliente(
      Cliente(
        id: cliente.id,
        razaoSocial: cliente.razaoSocial,
        nomeFantasia: cliente.nomeFantasia,
        cnpj: cliente.cnpj,
        cidade: cliente.cidade,
        whatsapp: cliente.whatsapp,
        telefone: cliente.telefone,
        endereco: cliente.endereco,
        tipoAtendimento: cliente.tipoAtendimento,
        periodicidadeTipo: cliente.periodicidadeTipo,
        periodicidadeValor: cliente.periodicidadeValor,
        proximoContato: proximoContato,
        historico: cliente.historico,
      ),
    );
  }

  DateTime _calcularProximoContato(Cliente cliente) {
    final agora = DateTime.now();
    if (cliente.periodicidadeTipo == TipoPeriodicidade.dias) {
      final dias = int.tryParse(cliente.periodicidadeValor) ?? 7;
      return agora.add(Duration(days: dias));
    }

    final dias = cliente.periodicidadeValor.split(',');
    final mapa = {
      'segunda': DateTime.monday,
      'terca': DateTime.tuesday,
      'quarta': DateTime.wednesday,
      'quinta': DateTime.thursday,
      'sexta': DateTime.friday,
      'sabado': DateTime.saturday,
      'domingo': DateTime.sunday,
    };

    final hojeSemana = agora.weekday;
    int melhorDelta = 7;

    for (final dia in dias) {
      final valor = mapa[dia.trim().toLowerCase()];
      if (valor == null) continue;

      final delta = (valor - hojeSemana) % 7;
      if (delta >= 0 && delta < melhorDelta) melhorDelta = delta;
    }

    return agora.add(Duration(days: melhorDelta == 0 ? 7 : melhorDelta));
  }

  Future<ResultadoImportacao> importarCsvBytes(
      List<List<String>> linhas) async {
    if (linhas.length <= 1) {
      return const ResultadoImportacao(importados: 0, ignorados: 0);
    }

    int inseridos = 0;
    int ignorados = 0;

    for (int i = 1; i < linhas.length; i++) {
      final linha = linhas[i];
      if (linha.length < 6) {
        ignorados++;
        continue;
      }

      final razaoSocial = linha[0].toString().trim();
      final nomeFantasia = linha[1].toString().trim();
      final cnpj = linha[2].toString().trim();
      final cidade = linha[3].toString().trim();
      final whatsapp = linha[4].toString().trim();
      final periodicidade = linha[5].toString().trim();
      final endereco = linha.length > 6 ? linha[6].toString().trim() : null;
      final telefone = linha.length > 7 ? linha[7].toString().trim() : null;

      if (razaoSocial.isEmpty || nomeFantasia.isEmpty || cidade.isEmpty) {
        ignorados++;
        continue;
      }

      final cliente = Cliente(
        id: const Uuid().v4(),
        razaoSocial: razaoSocial,
        nomeFantasia: nomeFantasia,
        cnpj: cnpj,
        cidade: cidade,
        whatsapp: whatsapp,
        endereco: endereco?.isEmpty ?? true ? null : endereco,
        telefone: telefone?.isEmpty ?? true ? null : telefone,
        tipoAtendimento: TipoAtendimento.whatsapp,
        periodicidadeTipo: TipoPeriodicidade.dias,
        periodicidadeValor: periodicidade.isEmpty ? '7' : periodicidade,
        proximoContato: DateTime.now().add(const Duration(days: 7)),
        historico: [],
      );

      await _repositorio.salvarCliente(cliente);
      inseridos++;
    }

    return ResultadoImportacao(importados: inseridos, ignorados: ignorados);
  }

  @override
  void dispose() {
    _inscricao.cancel();
    super.dispose();
  }

  void _ordenarCidadesCadastradas() {
    _cidadesCadastradas.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  void _mesclarCidadesDosClientes() {
    var alterado = false;

    for (final cliente in _clientes) {
      final existe = _cidadesCadastradas.any(
        (cidade) => cidade.toLowerCase() == cliente.cidade.toLowerCase(),
      );
      if (!existe) {
        _cidadesCadastradas.add(cliente.cidade);
        alterado = true;
      }
    }

    if (alterado) {
      _ordenarCidadesCadastradas();
      unawaited(_preferencias.salvarCidades(_cidadesCadastradas));
    }
  }

  void _sincronizarCidadesComClientes() {
    _mesclarCidadesDosClientes();
  }
}

class ResultadoImportacao {
  const ResultadoImportacao({required this.importados, required this.ignorados});

  final int importados;
  final int ignorados;
}
