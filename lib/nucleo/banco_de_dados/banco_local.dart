import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'banco_local.g.dart';

class ClientesTable extends Table {
  TextColumn get id => text()();
  TextColumn get nome => text()();
  TextColumn get cidade => text()();
  TextColumn get whatsapp => text()();
  TextColumn get telefone => text().nullable()();
  TextColumn get endereco => text().nullable()();
  TextColumn get tipoAtendimento => text()();
  TextColumn get periodicidadeTipo => text()();
  TextColumn get periodicidadeValor => text()();
  DateTimeColumn get proximoContato => dateTime()();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get atualizadoEm => dateTime()();
  BoolColumn get sincronizado => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class RegistrosTable extends Table {
  TextColumn get id => text()();
  TextColumn get idCliente => text()();
  TextColumn get tipo => text()();
  TextColumn get resultado => text()();
  TextColumn get observacao => text().nullable()();
  DateTimeColumn get dataHora => dateTime()();
  DateTimeColumn get atualizadoEm => dateTime()();
  BoolColumn get sincronizado => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class LembretesTable extends Table {
  TextColumn get id => text()();
  TextColumn get idCliente => text()();
  TextColumn get titulo => text()();
  TextColumn get descricao => text().nullable()();
  DateTimeColumn get dataHora => dateTime()();
  BoolColumn get concluido => boolean().withDefault(const Constant(false))();
  DateTimeColumn get atualizadoEm => dateTime()();
  BoolColumn get sincronizado => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [ClientesTable, RegistrosTable, LembretesTable])
class BancoLocal extends _$BancoLocal {
  BancoLocal() : super(_abrirConexao());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.addColumn(clientesTable, clientesTable.ativo);
          }
          if (from < 3) {
            await migrator.createTable(lembretesTable);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _abrirConexao() {
  return LazyDatabase(() async {
    final pasta = await getApplicationDocumentsDirectory();
    final arquivo = File(p.join(pasta.path, 'gestao_simples.db'));
    return NativeDatabase(arquivo);
  });
}

final bancoLocalProvider = Provider<BancoLocal>((ref) {
  return BancoLocal();
});
