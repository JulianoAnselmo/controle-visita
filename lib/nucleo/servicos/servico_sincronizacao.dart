import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dados/repositorios/repositorio_clientes.dart';
import '../../dominio/entidades/agenda_semanal.dart';
import '../../dominio/entidades/cliente.dart';
import '../../dominio/entidades/registro_contato.dart';
import 'servico_preferencias.dart';

final servicoSincronizacaoProvider = Provider<ServicoSincronizacao>((ref) {
  final repositorio = ref.watch(repositorioClientesProvider);
  final preferencias = ref.watch(servicoPreferenciasProvider);
  return ServicoSincronizacao(repositorio, preferencias);
});

class ServicoSincronizacao {
  ServicoSincronizacao(this._repositorio, this._preferencias);

  final RepositorioClientes _repositorio;
  final ServicoPreferencias _preferencias;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _sincronizando = false;

  /// Referencia do documento do usuario logado
  DocumentReference get _docUsuario =>
      _firestore.collection('usuarios').doc(_auth.currentUser!.uid);

  Future<void> sincronizar() async {
    if (_auth.currentUser == null) return;
    if (_sincronizando) return;
    _sincronizando = true;

    try {
      await _enviarPendentes();
      await _enviarConfiguracoes();
      await _baixarDaNuvem();
      await _baixarConfiguracoes();
    } on FirebaseException catch (_) {
      return;
    } catch (_) {
      return;
    } finally {
      _sincronizando = false;
    }
  }

  // ===========================================
  // ENVIAR dados locais -> Firestore
  // ===========================================

  Future<void> _enviarPendentes() async {
    final uid = _auth.currentUser!.uid;

    // Clientes
    final pendentesClientes = await _repositorio.buscarPendentesClientes();
    for (final cliente in pendentesClientes) {
      await _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('clientes')
          .doc(cliente.id)
          .set({
        'id': cliente.id,
        'razaoSocial': cliente.razaoSocial,
        'nomeFantasia': cliente.nomeFantasia,
        'cnpj': cliente.cnpj,
        'cidade': cliente.cidade,
        'whatsapp': cliente.whatsapp,
        'telefone': cliente.telefone,
        'endereco': cliente.endereco,
        'tipoAtendimento': cliente.tipoAtendimento,
        'periodicidadeTipo': cliente.periodicidadeTipo,
        'periodicidadeValor': cliente.periodicidadeValor,
        'proximoContato': cliente.proximoContato.toIso8601String(),
        'atualizadoEm': cliente.atualizadoEm.toIso8601String(),
      });
      await _repositorio.atualizarSincronizadoCliente(cliente.id, true);
    }

    // Registros de contato
    final pendentesRegistros = await _repositorio.buscarPendentesRegistros();
    for (final registro in pendentesRegistros) {
      await _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('clientes')
          .doc(registro.idCliente)
          .collection('contatos')
          .doc(registro.id)
          .set({
        'id': registro.id,
        'idCliente': registro.idCliente,
        'tipo': registro.tipo,
        'resultado': registro.resultado,
        'observacao': registro.observacao,
        'dataHora': registro.dataHora.toIso8601String(),
        'atualizadoEm': registro.atualizadoEm.toIso8601String(),
      });
      await _repositorio.atualizarSincronizadoRegistro(registro.id, true);
    }
  }

  /// Envia cidades e agenda semanal para Firestore
  Future<void> _enviarConfiguracoes() async {
    final cidades = _preferencias.obterCidades();
    final vinculos = _preferencias.obterAgendaSemanal();
    final horario = _preferencias.obterHorarioNotificacao();

    await _docUsuario.set({
      'cidades': cidades,
      'agenda': vinculos.map((v) => v.toJson()).toList(),
      'horarioNotificacao': horario,
      'atualizadoEm': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  // ===========================================
  // BAIXAR dados Firestore -> local
  // ===========================================

  Future<void> _baixarDaNuvem() async {
    final uid = _auth.currentUser!.uid;

    final snapshotClientes = await _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('clientes')
        .get();

    for (final docCliente in snapshotClientes.docs) {
      final dadosCliente = docCliente.data();
      dadosCliente['id'] ??= docCliente.id;
      final cliente = _restaurarCliente(dadosCliente);
      await _repositorio.salvarClienteSincronizado(cliente);

      final snapshotContatos = await _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('clientes')
          .doc(docCliente.id)
          .collection('contatos')
          .get();

      for (final docContato in snapshotContatos.docs) {
        final dadosContato = docContato.data();
        dadosContato['id'] ??= docContato.id;
        final contato = _restaurarRegistro(docCliente.id, dadosContato);
        await _repositorio.salvarRegistroSincronizado(contato);
      }
    }
  }

  /// Baixa cidades e agenda do Firestore para local
  Future<void> _baixarConfiguracoes() async {
    final doc = await _docUsuario.get();
    if (!doc.exists) return;

    final dados = doc.data() as Map<String, dynamic>?;
    if (dados == null) return;

    // Cidades
    if (dados['cidades'] != null) {
      final cidades = List<String>.from(dados['cidades'] as List);
      await _preferencias.salvarCidades(cidades);
    }

    // Agenda
    if (dados['agenda'] != null) {
      final listaAgenda = (dados['agenda'] as List)
          .map((item) =>
              VinculoDiaCidade.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      await _preferencias.salvarAgendaSemanal(listaAgenda);
    }

    // Horario
    if (dados['horarioNotificacao'] != null) {
      await _preferencias
          .salvarHorarioNotificacao(dados['horarioNotificacao'] as String);
    }
  }

  // ===========================================
  // Conversores
  // ===========================================

  Cliente _restaurarCliente(Map<String, dynamic> dados) {
    final tipoAtendimento =
        (dados['tipoAtendimento'] as String?) ?? 'whatsapp';
    final periodicidadeTipo =
        (dados['periodicidadeTipo'] as String?) ?? 'dias';

    return Cliente(
      id: (dados['id'] as String?) ?? '',
      razaoSocial:
          (dados['razaoSocial'] as String?) ?? (dados['nome'] as String?) ?? '',
      nomeFantasia:
          (dados['nomeFantasia'] as String?) ?? (dados['nome'] as String?) ?? '',
      cnpj: (dados['cnpj'] as String?) ?? '',
      cidade: dados['cidade'] as String,
      whatsapp: dados['whatsapp'] as String,
      telefone: dados['telefone'] as String?,
      endereco: dados['endereco'] as String?,
      tipoAtendimento: switch (tipoAtendimento) {
        'presencial' => TipoAtendimento.presencial,
        'ambos' => TipoAtendimento.ambos,
        _ => TipoAtendimento.whatsapp,
      },
      periodicidadeTipo: periodicidadeTipo == 'semana'
          ? TipoPeriodicidade.semanaFixa
          : TipoPeriodicidade.dias,
      periodicidadeValor: dados['periodicidadeValor'] as String,
      proximoContato: DateTime.parse(dados['proximoContato'] as String),
      historico: const [],
    );
  }

  RegistroContato _restaurarRegistro(
      String idCliente, Map<String, dynamic> dados) {
    final tipoContato = (dados['tipo'] as String?) ?? 'whatsapp';
    final resultadoContato = (dados['resultado'] as String?) ?? 'atendeu';

    return RegistroContato(
      id: (dados['id'] as String?) ?? '',
      idCliente: idCliente,
      tipo: switch (tipoContato) {
        'presencial' => TipoContato.presencial,
        'ligacao' => TipoContato.ligacao,
        _ => TipoContato.whatsapp,
      },
      resultado: switch (resultadoContato) {
        'naoRespondeu' => ResultadoContato.naoRespondeu,
        'remarcar' => ResultadoContato.remarcar,
        'semInteresse' => ResultadoContato.semInteresse,
        _ => ResultadoContato.atendeu,
      },
      dataHora: DateTime.parse(dados['dataHora'] as String),
      observacao: dados['observacao'] as String?,
    );
  }
}
