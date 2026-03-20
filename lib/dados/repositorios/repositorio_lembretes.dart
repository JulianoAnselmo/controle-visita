import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dominio/entidades/lembrete.dart';
import '../../nucleo/banco_de_dados/banco_local.dart';

final repositorioLembretesProvider = Provider<RepositorioLembretes>((ref) {
  final banco = ref.watch(bancoLocalProvider);
  return RepositorioLembretes(banco);
});

class RepositorioLembretes {
  RepositorioLembretes(this._banco);

  final BancoLocal _banco;

  Stream<List<Lembrete>> observarLembretes() {
    final query = (_banco.select(_banco.lembretesTable)
          ..orderBy([
            (t) => OrderingTerm.asc(t.concluido),
            (t) => OrderingTerm.asc(t.dataHora),
          ]))
        .watch();

    return query.map((linhas) {
      return linhas
          .map(
            (linha) => Lembrete(
              id: linha.id,
              idCliente: linha.idCliente,
              titulo: linha.titulo,
              descricao: linha.descricao,
              dataHora: linha.dataHora,
              concluido: linha.concluido,
              atualizadoEm: linha.atualizadoEm,
            ),
          )
          .toList();
    });
  }

  Future<void> salvarLembrete(Lembrete lembrete) async {
    await _banco.into(_banco.lembretesTable).insertOnConflictUpdate(
          LembretesTableCompanion.insert(
            id: lembrete.id,
            idCliente: lembrete.idCliente,
            titulo: lembrete.titulo,
            descricao: Value(lembrete.descricao),
            dataHora: lembrete.dataHora,
            concluido: Value(lembrete.concluido),
            atualizadoEm: lembrete.atualizadoEm,
            sincronizado: const Value(false),
          ),
        );
  }

  Future<void> atualizarConclusao(String id, bool concluido) async {
    await (_banco.update(_banco.lembretesTable)..where((t) => t.id.equals(id)))
        .write(
      LembretesTableCompanion(
        concluido: Value(concluido),
        atualizadoEm: Value(DateTime.now()),
        sincronizado: const Value(false),
      ),
    );
  }

  Future<void> atualizarDataHora(String id, DateTime dataHora) async {
    await (_banco.update(_banco.lembretesTable)..where((t) => t.id.equals(id)))
        .write(
      LembretesTableCompanion(
        dataHora: Value(dataHora),
        atualizadoEm: Value(DateTime.now()),
        sincronizado: const Value(false),
      ),
    );
  }

  Future<void> removerLembrete(String id) async {
    await (_banco.delete(_banco.lembretesTable)..where((t) => t.id.equals(id)))
        .go();
  }

  Future<void> limparTudo() async {
    await _banco.delete(_banco.lembretesTable).go();
  }
}
