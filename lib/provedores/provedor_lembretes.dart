import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../dados/repositorios/repositorio_lembretes.dart';
import '../dominio/entidades/lembrete.dart';
import '../nucleo/servicos/servico_notificacao.dart';

final provedorLembretes = ChangeNotifierProvider((ref) {
  final repositorio = ref.watch(repositorioLembretesProvider);
  final notificacao = ref.watch(servicoNotificacaoProvider);
  return EstadoLembretes(repositorio, notificacao);
});

class EstadoLembretes extends ChangeNotifier {
  EstadoLembretes(this._repositorio, this._notificacao) {
    _inscricao = _repositorio.observarLembretes().listen((lista) {
      _lembretes
        ..clear()
        ..addAll(lista);
      unawaited(_sincronizarNotificacoes());
      notifyListeners();
    });
  }

  final RepositorioLembretes _repositorio;
  final ServicoNotificacao _notificacao;
  late final StreamSubscription<List<Lembrete>> _inscricao;
  final List<Lembrete> _lembretes = [];

  List<Lembrete> get lembretes => List.unmodifiable(_lembretes);

  List<Lembrete> get lembretesPendentes {
    final itens = _lembretes.where((l) => !l.concluido).toList();
    itens.sort((a, b) => a.dataHora.compareTo(b.dataHora));
    return itens;
  }

  List<Lembrete> get lembretesConcluidos {
    final itens = _lembretes.where((l) => l.concluido).toList();
    itens.sort((a, b) => b.dataHora.compareTo(a.dataHora));
    return itens;
  }

  Future<void> criarLembrete({
    required String idCliente,
    required String titulo,
    required DateTime dataHora,
    String? descricao,
  }) async {
    final lembrete = Lembrete(
      id: const Uuid().v4(),
      idCliente: idCliente,
      titulo: titulo.trim(),
      descricao: descricao?.trim().isEmpty ?? true ? null : descricao!.trim(),
      dataHora: dataHora,
      concluido: false,
      atualizadoEm: DateTime.now(),
    );

    await _repositorio.salvarLembrete(lembrete);
  }

  Future<void> concluirLembrete(String id, bool concluido) async {
    await _repositorio.atualizarConclusao(id, concluido);
  }

  Future<void> reagendarLembrete(String id, DateTime dataHora) async {
    await _repositorio.atualizarDataHora(id, dataHora);
  }

  Future<void> adiarLembrete(String id, Duration duracao) async {
    final lembrete = _lembretes.firstWhere(
      (item) => item.id == id,
      orElse: () => throw ArgumentError('Lembrete nao encontrado'),
    );

    final agora = DateTime.now();
    final base = lembrete.dataHora.isAfter(agora) ? lembrete.dataHora : agora;
    final novaData = base.add(duracao);
    await _repositorio.atualizarDataHora(id, novaData);
  }

  Future<void> removerLembrete(String id) async {
    await _repositorio.removerLembrete(id);
    await _notificacao.cancelarLembretePorId(id);
  }

  Future<void> _sincronizarNotificacoes() async {
    for (final lembrete in _lembretes) {
      if (lembrete.concluido || lembrete.estaNoPassado) {
        await _notificacao.cancelarLembretePorId(lembrete.id);
        continue;
      }

      await _notificacao.agendarLembrete(
        idLembrete: lembrete.id,
        titulo: lembrete.titulo,
        corpo: lembrete.descricao ?? 'Hora de entrar em contato com o cliente.',
        dataHora: lembrete.dataHora,
      );
    }
  }

  @override
  void dispose() {
    _inscricao.cancel();
    super.dispose();
  }
}
