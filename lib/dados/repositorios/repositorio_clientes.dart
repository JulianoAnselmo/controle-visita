import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dominio/entidades/cliente.dart';
import '../../dominio/entidades/registro_contato.dart';
import '../../nucleo/banco_de_dados/banco_local.dart';

final repositorioClientesProvider = Provider<RepositorioClientes>((ref) {
  final banco = ref.watch(bancoLocalProvider);
  return RepositorioClientes(banco);
});

class RepositorioClientes {
  RepositorioClientes(this._banco);

  final BancoLocal _banco;

  Stream<List<Cliente>> observarClientes() {
    final queryClientes = (_banco.select(_banco.clientesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.nomeFantasia)]))
        .watch();
    final queryRegistros = (_banco.select(_banco.registrosTable)
          ..orderBy([(t) => OrderingTerm.desc(t.dataHora)]))
        .watch();

    return Stream.multi((emissor) {
      List<ClientesTableData> linhasClientes = const [];
      List<RegistrosTableData> linhasRegistros = const [];

      void emitir() {
        if (emissor.isClosed) return;

        final historicoPorCliente = <String, List<RegistroContato>>{};
        for (final registro in linhasRegistros) {
          final item = RegistroContato(
            id: registro.id,
            idCliente: registro.idCliente,
            tipo: _tipoContato(registro.tipo),
            resultado: _resultadoContato(registro.resultado),
            dataHora: registro.dataHora,
            observacao: registro.observacao,
          );

          historicoPorCliente
              .putIfAbsent(registro.idCliente, () => [])
              .add(item);
        }

        final clientes = linhasClientes.map((linha) {
          return Cliente(
            id: linha.id,
            razaoSocial: linha.razaoSocial,
            nomeFantasia: linha.nomeFantasia,
            cnpj: linha.cnpj,
            cidade: linha.cidade,
            whatsapp: linha.whatsapp,
            telefone: linha.telefone,
            endereco: linha.endereco,
            tipoAtendimento: _tipoAtendimento(linha.tipoAtendimento),
            periodicidadeTipo: _tipoPeriodicidade(linha.periodicidadeTipo),
            periodicidadeValor: linha.periodicidadeValor,
            proximoContato: linha.proximoContato,
            historico: historicoPorCliente[linha.id] ?? [],
          );
        }).toList();

        emissor.add(clientes);
      }

      final subClientes = queryClientes.listen((dados) {
        linhasClientes = dados;
        emitir();
      });
      final subRegistros = queryRegistros.listen((dados) {
        linhasRegistros = dados;
        emitir();
      });

      emissor.onCancel = () async {
        await subClientes.cancel();
        await subRegistros.cancel();
      };
    });
  }

  Future<void> salvarCliente(Cliente cliente) async {
    await _salvarClienteInterno(cliente, sincronizado: false);
  }

  Future<void> salvarClienteSincronizado(Cliente cliente) async {
    await _salvarClienteInterno(cliente, sincronizado: true);
  }

  Future<void> _salvarClienteInterno(
    Cliente cliente, {
    required bool sincronizado,
  }) async {
    await _banco.into(_banco.clientesTable).insertOnConflictUpdate(
          ClientesTableCompanion.insert(
            id: cliente.id,
            razaoSocial: cliente.razaoSocial,
            nomeFantasia: cliente.nomeFantasia,
            cnpj: cliente.cnpj,
            cidade: cliente.cidade,
            whatsapp: cliente.whatsapp,
            telefone: Value(cliente.telefone),
            endereco: Value(cliente.endereco),
            tipoAtendimento: _tipoAtendimentoTexto(cliente.tipoAtendimento),
            periodicidadeTipo: _tipoPeriodicidadeTexto(cliente.periodicidadeTipo),
            periodicidadeValor: cliente.periodicidadeValor,
            proximoContato: cliente.proximoContato,
            atualizadoEm: DateTime.now(),
            sincronizado: Value(sincronizado),
          ),
        );
  }

  Future<void> salvarRegistro(RegistroContato registro) async {
    await _salvarRegistroInterno(registro, sincronizado: false);
  }

  Future<void> salvarRegistroSincronizado(RegistroContato registro) async {
    await _salvarRegistroInterno(registro, sincronizado: true);
  }

  Future<void> _salvarRegistroInterno(
    RegistroContato registro, {
    required bool sincronizado,
  }) async {
    await _banco.into(_banco.registrosTable).insertOnConflictUpdate(
          RegistrosTableCompanion.insert(
            id: registro.id,
            idCliente: registro.idCliente,
            tipo: _tipoContatoTexto(registro.tipo),
            resultado: _resultadoContatoTexto(registro.resultado),
            observacao: Value(registro.observacao),
            dataHora: registro.dataHora,
            atualizadoEm: DateTime.now(),
            sincronizado: Value(sincronizado),
          ),
        );
  }

  Future<void> removerRegistro(String id) async {
    await (_banco.delete(_banco.registrosTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  Future<void> removerCliente(String id) async {
    // Remove registros do cliente primeiro
    await (_banco.delete(_banco.registrosTable)
          ..where((t) => t.idCliente.equals(id)))
        .go();
    // Remove o cliente
    await (_banco.delete(_banco.clientesTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }

  Future<void> limparTudo() async {
    await _banco.transaction(() async {
      await _banco.delete(_banco.registrosTable).go();
      await _banco.delete(_banco.clientesTable).go();
    });
  }

  Future<void> atualizarSincronizadoCliente(String id, bool valor) async {
    await (_banco.update(_banco.clientesTable)
          ..where((t) => t.id.equals(id)))
        .write(ClientesTableCompanion(sincronizado: Value(valor)));
  }

  Future<void> atualizarSincronizadoRegistro(String id, bool valor) async {
    await (_banco.update(_banco.registrosTable)
          ..where((t) => t.id.equals(id)))
        .write(RegistrosTableCompanion(sincronizado: Value(valor)));
  }

  Future<List<ClientesTableData>> buscarPendentesClientes() {
    return (_banco.select(_banco.clientesTable)
          ..where((t) => t.sincronizado.equals(false)))
        .get();
  }

  Future<List<RegistrosTableData>> buscarPendentesRegistros() {
    return (_banco.select(_banco.registrosTable)
          ..where((t) => t.sincronizado.equals(false)))
        .get();
  }

  TipoAtendimento _tipoAtendimento(String valor) {
    switch (valor) {
      case 'presencial':
        return TipoAtendimento.presencial;
      case 'ambos':
        return TipoAtendimento.ambos;
      default:
        return TipoAtendimento.whatsapp;
    }
  }

  String _tipoAtendimentoTexto(TipoAtendimento tipo) {
    return switch (tipo) {
      TipoAtendimento.presencial => 'presencial',
      TipoAtendimento.whatsapp => 'whatsapp',
      TipoAtendimento.ambos => 'ambos',
    };
  }

  TipoPeriodicidade _tipoPeriodicidade(String valor) {
    return valor == 'semana' ? TipoPeriodicidade.semanaFixa : TipoPeriodicidade.dias;
  }

  String _tipoPeriodicidadeTexto(TipoPeriodicidade tipo) {
    return tipo == TipoPeriodicidade.semanaFixa ? 'semana' : 'dias';
  }

  TipoContato _tipoContato(String valor) {
    return switch (valor) {
      'presencial' => TipoContato.presencial,
      'ligacao' => TipoContato.ligacao,
      _ => TipoContato.whatsapp,
    };
  }

  String _tipoContatoTexto(TipoContato tipo) {
    return switch (tipo) {
      TipoContato.presencial => 'presencial',
      TipoContato.ligacao => 'ligacao',
      TipoContato.whatsapp => 'whatsapp',
    };
  }

  ResultadoContato _resultadoContato(String valor) {
    return switch (valor) {
      'naoRespondeu' => ResultadoContato.naoRespondeu,
      'remarcar' => ResultadoContato.remarcar,
      'semInteresse' => ResultadoContato.semInteresse,
      _ => ResultadoContato.atendeu,
    };
  }

  String _resultadoContatoTexto(ResultadoContato resultado) {
    return switch (resultado) {
      ResultadoContato.atendeu => 'atendeu',
      ResultadoContato.naoRespondeu => 'naoRespondeu',
      ResultadoContato.remarcar => 'remarcar',
      ResultadoContato.semInteresse => 'semInteresse',
    };
  }
}
