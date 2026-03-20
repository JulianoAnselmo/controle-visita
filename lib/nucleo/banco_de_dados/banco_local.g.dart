// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco_local.dart';

// ignore_for_file: type=lint
class $ClientesTableTable extends ClientesTable
    with TableInfo<$ClientesTableTable, ClientesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _razaoSocialMeta =
      const VerificationMeta('razaoSocial');
  @override
  late final GeneratedColumn<String> razaoSocial = GeneratedColumn<String>(
      'razao_social', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nomeFantasiaMeta =
      const VerificationMeta('nomeFantasia');
  @override
  late final GeneratedColumn<String> nomeFantasia = GeneratedColumn<String>(
      'nome_fantasia', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cnpjMeta = const VerificationMeta('cnpj');
  @override
  late final GeneratedColumn<String> cnpj = GeneratedColumn<String>(
      'cnpj', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cidadeMeta = const VerificationMeta('cidade');
  @override
  late final GeneratedColumn<String> cidade = GeneratedColumn<String>(
      'cidade', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _whatsappMeta =
      const VerificationMeta('whatsapp');
  @override
  late final GeneratedColumn<String> whatsapp = GeneratedColumn<String>(
      'whatsapp', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _telefoneMeta =
      const VerificationMeta('telefone');
  @override
  late final GeneratedColumn<String> telefone = GeneratedColumn<String>(
      'telefone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _enderecoMeta =
      const VerificationMeta('endereco');
  @override
  late final GeneratedColumn<String> endereco = GeneratedColumn<String>(
      'endereco', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tipoAtendimentoMeta =
      const VerificationMeta('tipoAtendimento');
  @override
  late final GeneratedColumn<String> tipoAtendimento = GeneratedColumn<String>(
      'tipo_atendimento', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _periodicidadeTipoMeta =
      const VerificationMeta('periodicidadeTipo');
  @override
  late final GeneratedColumn<String> periodicidadeTipo =
      GeneratedColumn<String>('periodicidade_tipo', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _periodicidadeValorMeta =
      const VerificationMeta('periodicidadeValor');
  @override
  late final GeneratedColumn<String> periodicidadeValor =
      GeneratedColumn<String>('periodicidade_valor', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _proximoContatoMeta =
      const VerificationMeta('proximoContato');
  @override
  late final GeneratedColumn<DateTime> proximoContato =
      GeneratedColumn<DateTime>('proximo_contato', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
      'ativo', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("ativo" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _atualizadoEmMeta =
      const VerificationMeta('atualizadoEm');
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
      'atualizado_em', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _sincronizadoMeta =
      const VerificationMeta('sincronizado');
  @override
  late final GeneratedColumn<bool> sincronizado = GeneratedColumn<bool>(
      'sincronizado', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sincronizado" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        razaoSocial,
        nomeFantasia,
        cnpj,
        cidade,
        whatsapp,
        telefone,
        endereco,
        tipoAtendimento,
        periodicidadeTipo,
        periodicidadeValor,
        proximoContato,
        ativo,
        atualizadoEm,
        sincronizado
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes_table';
  @override
  VerificationContext validateIntegrity(Insertable<ClientesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('razao_social')) {
      context.handle(
          _razaoSocialMeta,
          razaoSocial.isAcceptableOrUnknown(
              data['razao_social']!, _razaoSocialMeta));
    } else if (isInserting) {
      context.missing(_razaoSocialMeta);
    }
    if (data.containsKey('nome_fantasia')) {
      context.handle(
          _nomeFantasiaMeta,
          nomeFantasia.isAcceptableOrUnknown(
              data['nome_fantasia']!, _nomeFantasiaMeta));
    } else if (isInserting) {
      context.missing(_nomeFantasiaMeta);
    }
    if (data.containsKey('cnpj')) {
      context.handle(
          _cnpjMeta, cnpj.isAcceptableOrUnknown(data['cnpj']!, _cnpjMeta));
    } else if (isInserting) {
      context.missing(_cnpjMeta);
    }
    if (data.containsKey('cidade')) {
      context.handle(_cidadeMeta,
          cidade.isAcceptableOrUnknown(data['cidade']!, _cidadeMeta));
    } else if (isInserting) {
      context.missing(_cidadeMeta);
    }
    if (data.containsKey('whatsapp')) {
      context.handle(_whatsappMeta,
          whatsapp.isAcceptableOrUnknown(data['whatsapp']!, _whatsappMeta));
    } else if (isInserting) {
      context.missing(_whatsappMeta);
    }
    if (data.containsKey('telefone')) {
      context.handle(_telefoneMeta,
          telefone.isAcceptableOrUnknown(data['telefone']!, _telefoneMeta));
    }
    if (data.containsKey('endereco')) {
      context.handle(_enderecoMeta,
          endereco.isAcceptableOrUnknown(data['endereco']!, _enderecoMeta));
    }
    if (data.containsKey('tipo_atendimento')) {
      context.handle(
          _tipoAtendimentoMeta,
          tipoAtendimento.isAcceptableOrUnknown(
              data['tipo_atendimento']!, _tipoAtendimentoMeta));
    } else if (isInserting) {
      context.missing(_tipoAtendimentoMeta);
    }
    if (data.containsKey('periodicidade_tipo')) {
      context.handle(
          _periodicidadeTipoMeta,
          periodicidadeTipo.isAcceptableOrUnknown(
              data['periodicidade_tipo']!, _periodicidadeTipoMeta));
    } else if (isInserting) {
      context.missing(_periodicidadeTipoMeta);
    }
    if (data.containsKey('periodicidade_valor')) {
      context.handle(
          _periodicidadeValorMeta,
          periodicidadeValor.isAcceptableOrUnknown(
              data['periodicidade_valor']!, _periodicidadeValorMeta));
    } else if (isInserting) {
      context.missing(_periodicidadeValorMeta);
    }
    if (data.containsKey('proximo_contato')) {
      context.handle(
          _proximoContatoMeta,
          proximoContato.isAcceptableOrUnknown(
              data['proximo_contato']!, _proximoContatoMeta));
    } else if (isInserting) {
      context.missing(_proximoContatoMeta);
    }
    if (data.containsKey('ativo')) {
      context.handle(
          _ativoMeta, ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta));
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
          _atualizadoEmMeta,
          atualizadoEm.isAcceptableOrUnknown(
              data['atualizado_em']!, _atualizadoEmMeta));
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('sincronizado')) {
      context.handle(
          _sincronizadoMeta,
          sincronizado.isAcceptableOrUnknown(
              data['sincronizado']!, _sincronizadoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClientesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClientesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      razaoSocial: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}razao_social'])!,
      nomeFantasia: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nome_fantasia'])!,
      cnpj: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cnpj'])!,
      cidade: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cidade'])!,
      whatsapp: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}whatsapp'])!,
      telefone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}telefone']),
      endereco: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}endereco']),
      tipoAtendimento: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}tipo_atendimento'])!,
      periodicidadeTipo: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}periodicidade_tipo'])!,
      periodicidadeValor: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}periodicidade_valor'])!,
      proximoContato: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}proximo_contato'])!,
      ativo: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}ativo'])!,
      atualizadoEm: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}atualizado_em'])!,
      sincronizado: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sincronizado'])!,
    );
  }

  @override
  $ClientesTableTable createAlias(String alias) {
    return $ClientesTableTable(attachedDatabase, alias);
  }
}

class ClientesTableData extends DataClass
    implements Insertable<ClientesTableData> {
  final String id;
  final String razaoSocial;
  final String nomeFantasia;
  final String cnpj;
  final String cidade;
  final String whatsapp;
  final String? telefone;
  final String? endereco;
  final String tipoAtendimento;
  final String periodicidadeTipo;
  final String periodicidadeValor;
  final DateTime proximoContato;
  final bool ativo;
  final DateTime atualizadoEm;
  final bool sincronizado;
  const ClientesTableData(
      {required this.id,
      required this.razaoSocial,
      required this.nomeFantasia,
      required this.cnpj,
      required this.cidade,
      required this.whatsapp,
      this.telefone,
      this.endereco,
      required this.tipoAtendimento,
      required this.periodicidadeTipo,
      required this.periodicidadeValor,
      required this.proximoContato,
      required this.ativo,
      required this.atualizadoEm,
      required this.sincronizado});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['razao_social'] = Variable<String>(razaoSocial);
    map['nome_fantasia'] = Variable<String>(nomeFantasia);
    map['cnpj'] = Variable<String>(cnpj);
    map['cidade'] = Variable<String>(cidade);
    map['whatsapp'] = Variable<String>(whatsapp);
    if (!nullToAbsent || telefone != null) {
      map['telefone'] = Variable<String>(telefone);
    }
    if (!nullToAbsent || endereco != null) {
      map['endereco'] = Variable<String>(endereco);
    }
    map['tipo_atendimento'] = Variable<String>(tipoAtendimento);
    map['periodicidade_tipo'] = Variable<String>(periodicidadeTipo);
    map['periodicidade_valor'] = Variable<String>(periodicidadeValor);
    map['proximo_contato'] = Variable<DateTime>(proximoContato);
    map['ativo'] = Variable<bool>(ativo);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    map['sincronizado'] = Variable<bool>(sincronizado);
    return map;
  }

  ClientesTableCompanion toCompanion(bool nullToAbsent) {
    return ClientesTableCompanion(
      id: Value(id),
      razaoSocial: Value(razaoSocial),
      nomeFantasia: Value(nomeFantasia),
      cnpj: Value(cnpj),
      cidade: Value(cidade),
      whatsapp: Value(whatsapp),
      telefone: telefone == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone),
      endereco: endereco == null && nullToAbsent
          ? const Value.absent()
          : Value(endereco),
      tipoAtendimento: Value(tipoAtendimento),
      periodicidadeTipo: Value(periodicidadeTipo),
      periodicidadeValor: Value(periodicidadeValor),
      proximoContato: Value(proximoContato),
      ativo: Value(ativo),
      atualizadoEm: Value(atualizadoEm),
      sincronizado: Value(sincronizado),
    );
  }

  factory ClientesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClientesTableData(
      id: serializer.fromJson<String>(json['id']),
      razaoSocial: serializer.fromJson<String>(json['razaoSocial']),
      nomeFantasia: serializer.fromJson<String>(json['nomeFantasia']),
      cnpj: serializer.fromJson<String>(json['cnpj']),
      cidade: serializer.fromJson<String>(json['cidade']),
      whatsapp: serializer.fromJson<String>(json['whatsapp']),
      telefone: serializer.fromJson<String?>(json['telefone']),
      endereco: serializer.fromJson<String?>(json['endereco']),
      tipoAtendimento: serializer.fromJson<String>(json['tipoAtendimento']),
      periodicidadeTipo: serializer.fromJson<String>(json['periodicidadeTipo']),
      periodicidadeValor:
          serializer.fromJson<String>(json['periodicidadeValor']),
      proximoContato: serializer.fromJson<DateTime>(json['proximoContato']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      sincronizado: serializer.fromJson<bool>(json['sincronizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'razaoSocial': serializer.toJson<String>(razaoSocial),
      'nomeFantasia': serializer.toJson<String>(nomeFantasia),
      'cnpj': serializer.toJson<String>(cnpj),
      'cidade': serializer.toJson<String>(cidade),
      'whatsapp': serializer.toJson<String>(whatsapp),
      'telefone': serializer.toJson<String?>(telefone),
      'endereco': serializer.toJson<String?>(endereco),
      'tipoAtendimento': serializer.toJson<String>(tipoAtendimento),
      'periodicidadeTipo': serializer.toJson<String>(periodicidadeTipo),
      'periodicidadeValor': serializer.toJson<String>(periodicidadeValor),
      'proximoContato': serializer.toJson<DateTime>(proximoContato),
      'ativo': serializer.toJson<bool>(ativo),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'sincronizado': serializer.toJson<bool>(sincronizado),
    };
  }

  ClientesTableData copyWith(
          {String? id,
          String? razaoSocial,
          String? nomeFantasia,
          String? cnpj,
          String? cidade,
          String? whatsapp,
          Value<String?> telefone = const Value.absent(),
          Value<String?> endereco = const Value.absent(),
          String? tipoAtendimento,
          String? periodicidadeTipo,
          String? periodicidadeValor,
          DateTime? proximoContato,
          bool? ativo,
          DateTime? atualizadoEm,
          bool? sincronizado}) =>
      ClientesTableData(
        id: id ?? this.id,
        razaoSocial: razaoSocial ?? this.razaoSocial,
        nomeFantasia: nomeFantasia ?? this.nomeFantasia,
        cnpj: cnpj ?? this.cnpj,
        cidade: cidade ?? this.cidade,
        whatsapp: whatsapp ?? this.whatsapp,
        telefone: telefone.present ? telefone.value : this.telefone,
        endereco: endereco.present ? endereco.value : this.endereco,
        tipoAtendimento: tipoAtendimento ?? this.tipoAtendimento,
        periodicidadeTipo: periodicidadeTipo ?? this.periodicidadeTipo,
        periodicidadeValor: periodicidadeValor ?? this.periodicidadeValor,
        proximoContato: proximoContato ?? this.proximoContato,
        ativo: ativo ?? this.ativo,
        atualizadoEm: atualizadoEm ?? this.atualizadoEm,
        sincronizado: sincronizado ?? this.sincronizado,
      );
  ClientesTableData copyWithCompanion(ClientesTableCompanion data) {
    return ClientesTableData(
      id: data.id.present ? data.id.value : this.id,
      razaoSocial:
          data.razaoSocial.present ? data.razaoSocial.value : this.razaoSocial,
      nomeFantasia: data.nomeFantasia.present
          ? data.nomeFantasia.value
          : this.nomeFantasia,
      cnpj: data.cnpj.present ? data.cnpj.value : this.cnpj,
      cidade: data.cidade.present ? data.cidade.value : this.cidade,
      whatsapp: data.whatsapp.present ? data.whatsapp.value : this.whatsapp,
      telefone: data.telefone.present ? data.telefone.value : this.telefone,
      endereco: data.endereco.present ? data.endereco.value : this.endereco,
      tipoAtendimento: data.tipoAtendimento.present
          ? data.tipoAtendimento.value
          : this.tipoAtendimento,
      periodicidadeTipo: data.periodicidadeTipo.present
          ? data.periodicidadeTipo.value
          : this.periodicidadeTipo,
      periodicidadeValor: data.periodicidadeValor.present
          ? data.periodicidadeValor.value
          : this.periodicidadeValor,
      proximoContato: data.proximoContato.present
          ? data.proximoContato.value
          : this.proximoContato,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      sincronizado: data.sincronizado.present
          ? data.sincronizado.value
          : this.sincronizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClientesTableData(')
          ..write('id: $id, ')
          ..write('razaoSocial: $razaoSocial, ')
          ..write('nomeFantasia: $nomeFantasia, ')
          ..write('cnpj: $cnpj, ')
          ..write('cidade: $cidade, ')
          ..write('whatsapp: $whatsapp, ')
          ..write('telefone: $telefone, ')
          ..write('endereco: $endereco, ')
          ..write('tipoAtendimento: $tipoAtendimento, ')
          ..write('periodicidadeTipo: $periodicidadeTipo, ')
          ..write('periodicidadeValor: $periodicidadeValor, ')
          ..write('proximoContato: $proximoContato, ')
          ..write('ativo: $ativo, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('sincronizado: $sincronizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      razaoSocial,
      nomeFantasia,
      cnpj,
      cidade,
      whatsapp,
      telefone,
      endereco,
      tipoAtendimento,
      periodicidadeTipo,
      periodicidadeValor,
      proximoContato,
      ativo,
      atualizadoEm,
      sincronizado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClientesTableData &&
          other.id == this.id &&
          other.razaoSocial == this.razaoSocial &&
          other.nomeFantasia == this.nomeFantasia &&
          other.cnpj == this.cnpj &&
          other.cidade == this.cidade &&
          other.whatsapp == this.whatsapp &&
          other.telefone == this.telefone &&
          other.endereco == this.endereco &&
          other.tipoAtendimento == this.tipoAtendimento &&
          other.periodicidadeTipo == this.periodicidadeTipo &&
          other.periodicidadeValor == this.periodicidadeValor &&
          other.proximoContato == this.proximoContato &&
          other.ativo == this.ativo &&
          other.atualizadoEm == this.atualizadoEm &&
          other.sincronizado == this.sincronizado);
}

class ClientesTableCompanion extends UpdateCompanion<ClientesTableData> {
  final Value<String> id;
  final Value<String> razaoSocial;
  final Value<String> nomeFantasia;
  final Value<String> cnpj;
  final Value<String> cidade;
  final Value<String> whatsapp;
  final Value<String?> telefone;
  final Value<String?> endereco;
  final Value<String> tipoAtendimento;
  final Value<String> periodicidadeTipo;
  final Value<String> periodicidadeValor;
  final Value<DateTime> proximoContato;
  final Value<bool> ativo;
  final Value<DateTime> atualizadoEm;
  final Value<bool> sincronizado;
  final Value<int> rowid;
  const ClientesTableCompanion({
    this.id = const Value.absent(),
    this.razaoSocial = const Value.absent(),
    this.nomeFantasia = const Value.absent(),
    this.cnpj = const Value.absent(),
    this.cidade = const Value.absent(),
    this.whatsapp = const Value.absent(),
    this.telefone = const Value.absent(),
    this.endereco = const Value.absent(),
    this.tipoAtendimento = const Value.absent(),
    this.periodicidadeTipo = const Value.absent(),
    this.periodicidadeValor = const Value.absent(),
    this.proximoContato = const Value.absent(),
    this.ativo = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.sincronizado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientesTableCompanion.insert({
    required String id,
    required String razaoSocial,
    required String nomeFantasia,
    required String cnpj,
    required String cidade,
    required String whatsapp,
    this.telefone = const Value.absent(),
    this.endereco = const Value.absent(),
    required String tipoAtendimento,
    required String periodicidadeTipo,
    required String periodicidadeValor,
    required DateTime proximoContato,
    this.ativo = const Value.absent(),
    required DateTime atualizadoEm,
    this.sincronizado = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        razaoSocial = Value(razaoSocial),
        nomeFantasia = Value(nomeFantasia),
        cnpj = Value(cnpj),
        cidade = Value(cidade),
        whatsapp = Value(whatsapp),
        tipoAtendimento = Value(tipoAtendimento),
        periodicidadeTipo = Value(periodicidadeTipo),
        periodicidadeValor = Value(periodicidadeValor),
        proximoContato = Value(proximoContato),
        atualizadoEm = Value(atualizadoEm);
  static Insertable<ClientesTableData> custom({
    Expression<String>? id,
    Expression<String>? razaoSocial,
    Expression<String>? nomeFantasia,
    Expression<String>? cnpj,
    Expression<String>? cidade,
    Expression<String>? whatsapp,
    Expression<String>? telefone,
    Expression<String>? endereco,
    Expression<String>? tipoAtendimento,
    Expression<String>? periodicidadeTipo,
    Expression<String>? periodicidadeValor,
    Expression<DateTime>? proximoContato,
    Expression<bool>? ativo,
    Expression<DateTime>? atualizadoEm,
    Expression<bool>? sincronizado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (razaoSocial != null) 'razao_social': razaoSocial,
      if (nomeFantasia != null) 'nome_fantasia': nomeFantasia,
      if (cnpj != null) 'cnpj': cnpj,
      if (cidade != null) 'cidade': cidade,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (telefone != null) 'telefone': telefone,
      if (endereco != null) 'endereco': endereco,
      if (tipoAtendimento != null) 'tipo_atendimento': tipoAtendimento,
      if (periodicidadeTipo != null) 'periodicidade_tipo': periodicidadeTipo,
      if (periodicidadeValor != null) 'periodicidade_valor': periodicidadeValor,
      if (proximoContato != null) 'proximo_contato': proximoContato,
      if (ativo != null) 'ativo': ativo,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (sincronizado != null) 'sincronizado': sincronizado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? razaoSocial,
      Value<String>? nomeFantasia,
      Value<String>? cnpj,
      Value<String>? cidade,
      Value<String>? whatsapp,
      Value<String?>? telefone,
      Value<String?>? endereco,
      Value<String>? tipoAtendimento,
      Value<String>? periodicidadeTipo,
      Value<String>? periodicidadeValor,
      Value<DateTime>? proximoContato,
      Value<bool>? ativo,
      Value<DateTime>? atualizadoEm,
      Value<bool>? sincronizado,
      Value<int>? rowid}) {
    return ClientesTableCompanion(
      id: id ?? this.id,
      razaoSocial: razaoSocial ?? this.razaoSocial,
      nomeFantasia: nomeFantasia ?? this.nomeFantasia,
      cnpj: cnpj ?? this.cnpj,
      cidade: cidade ?? this.cidade,
      whatsapp: whatsapp ?? this.whatsapp,
      telefone: telefone ?? this.telefone,
      endereco: endereco ?? this.endereco,
      tipoAtendimento: tipoAtendimento ?? this.tipoAtendimento,
      periodicidadeTipo: periodicidadeTipo ?? this.periodicidadeTipo,
      periodicidadeValor: periodicidadeValor ?? this.periodicidadeValor,
      proximoContato: proximoContato ?? this.proximoContato,
      ativo: ativo ?? this.ativo,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      sincronizado: sincronizado ?? this.sincronizado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (razaoSocial.present) {
      map['razao_social'] = Variable<String>(razaoSocial.value);
    }
    if (nomeFantasia.present) {
      map['nome_fantasia'] = Variable<String>(nomeFantasia.value);
    }
    if (cnpj.present) {
      map['cnpj'] = Variable<String>(cnpj.value);
    }
    if (cidade.present) {
      map['cidade'] = Variable<String>(cidade.value);
    }
    if (whatsapp.present) {
      map['whatsapp'] = Variable<String>(whatsapp.value);
    }
    if (telefone.present) {
      map['telefone'] = Variable<String>(telefone.value);
    }
    if (endereco.present) {
      map['endereco'] = Variable<String>(endereco.value);
    }
    if (tipoAtendimento.present) {
      map['tipo_atendimento'] = Variable<String>(tipoAtendimento.value);
    }
    if (periodicidadeTipo.present) {
      map['periodicidade_tipo'] = Variable<String>(periodicidadeTipo.value);
    }
    if (periodicidadeValor.present) {
      map['periodicidade_valor'] = Variable<String>(periodicidadeValor.value);
    }
    if (proximoContato.present) {
      map['proximo_contato'] = Variable<DateTime>(proximoContato.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (sincronizado.present) {
      map['sincronizado'] = Variable<bool>(sincronizado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesTableCompanion(')
          ..write('id: $id, ')
          ..write('razaoSocial: $razaoSocial, ')
          ..write('nomeFantasia: $nomeFantasia, ')
          ..write('cnpj: $cnpj, ')
          ..write('cidade: $cidade, ')
          ..write('whatsapp: $whatsapp, ')
          ..write('telefone: $telefone, ')
          ..write('endereco: $endereco, ')
          ..write('tipoAtendimento: $tipoAtendimento, ')
          ..write('periodicidadeTipo: $periodicidadeTipo, ')
          ..write('periodicidadeValor: $periodicidadeValor, ')
          ..write('proximoContato: $proximoContato, ')
          ..write('ativo: $ativo, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('sincronizado: $sincronizado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RegistrosTableTable extends RegistrosTable
    with TableInfo<$RegistrosTableTable, RegistrosTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idClienteMeta =
      const VerificationMeta('idCliente');
  @override
  late final GeneratedColumn<String> idCliente = GeneratedColumn<String>(
      'id_cliente', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
      'tipo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _resultadoMeta =
      const VerificationMeta('resultado');
  @override
  late final GeneratedColumn<String> resultado = GeneratedColumn<String>(
      'resultado', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _observacaoMeta =
      const VerificationMeta('observacao');
  @override
  late final GeneratedColumn<String> observacao = GeneratedColumn<String>(
      'observacao', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dataHoraMeta =
      const VerificationMeta('dataHora');
  @override
  late final GeneratedColumn<DateTime> dataHora = GeneratedColumn<DateTime>(
      'data_hora', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _atualizadoEmMeta =
      const VerificationMeta('atualizadoEm');
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
      'atualizado_em', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _sincronizadoMeta =
      const VerificationMeta('sincronizado');
  @override
  late final GeneratedColumn<bool> sincronizado = GeneratedColumn<bool>(
      'sincronizado', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sincronizado" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        idCliente,
        tipo,
        resultado,
        observacao,
        dataHora,
        atualizadoEm,
        sincronizado
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros_table';
  @override
  VerificationContext validateIntegrity(Insertable<RegistrosTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('id_cliente')) {
      context.handle(_idClienteMeta,
          idCliente.isAcceptableOrUnknown(data['id_cliente']!, _idClienteMeta));
    } else if (isInserting) {
      context.missing(_idClienteMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
          _tipoMeta, tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta));
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('resultado')) {
      context.handle(_resultadoMeta,
          resultado.isAcceptableOrUnknown(data['resultado']!, _resultadoMeta));
    } else if (isInserting) {
      context.missing(_resultadoMeta);
    }
    if (data.containsKey('observacao')) {
      context.handle(
          _observacaoMeta,
          observacao.isAcceptableOrUnknown(
              data['observacao']!, _observacaoMeta));
    }
    if (data.containsKey('data_hora')) {
      context.handle(_dataHoraMeta,
          dataHora.isAcceptableOrUnknown(data['data_hora']!, _dataHoraMeta));
    } else if (isInserting) {
      context.missing(_dataHoraMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
          _atualizadoEmMeta,
          atualizadoEm.isAcceptableOrUnknown(
              data['atualizado_em']!, _atualizadoEmMeta));
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('sincronizado')) {
      context.handle(
          _sincronizadoMeta,
          sincronizado.isAcceptableOrUnknown(
              data['sincronizado']!, _sincronizadoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegistrosTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistrosTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      idCliente: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id_cliente'])!,
      tipo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      resultado: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}resultado'])!,
      observacao: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}observacao']),
      dataHora: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}data_hora'])!,
      atualizadoEm: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}atualizado_em'])!,
      sincronizado: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sincronizado'])!,
    );
  }

  @override
  $RegistrosTableTable createAlias(String alias) {
    return $RegistrosTableTable(attachedDatabase, alias);
  }
}

class RegistrosTableData extends DataClass
    implements Insertable<RegistrosTableData> {
  final String id;
  final String idCliente;
  final String tipo;
  final String resultado;
  final String? observacao;
  final DateTime dataHora;
  final DateTime atualizadoEm;
  final bool sincronizado;
  const RegistrosTableData(
      {required this.id,
      required this.idCliente,
      required this.tipo,
      required this.resultado,
      this.observacao,
      required this.dataHora,
      required this.atualizadoEm,
      required this.sincronizado});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['id_cliente'] = Variable<String>(idCliente);
    map['tipo'] = Variable<String>(tipo);
    map['resultado'] = Variable<String>(resultado);
    if (!nullToAbsent || observacao != null) {
      map['observacao'] = Variable<String>(observacao);
    }
    map['data_hora'] = Variable<DateTime>(dataHora);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    map['sincronizado'] = Variable<bool>(sincronizado);
    return map;
  }

  RegistrosTableCompanion toCompanion(bool nullToAbsent) {
    return RegistrosTableCompanion(
      id: Value(id),
      idCliente: Value(idCliente),
      tipo: Value(tipo),
      resultado: Value(resultado),
      observacao: observacao == null && nullToAbsent
          ? const Value.absent()
          : Value(observacao),
      dataHora: Value(dataHora),
      atualizadoEm: Value(atualizadoEm),
      sincronizado: Value(sincronizado),
    );
  }

  factory RegistrosTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistrosTableData(
      id: serializer.fromJson<String>(json['id']),
      idCliente: serializer.fromJson<String>(json['idCliente']),
      tipo: serializer.fromJson<String>(json['tipo']),
      resultado: serializer.fromJson<String>(json['resultado']),
      observacao: serializer.fromJson<String?>(json['observacao']),
      dataHora: serializer.fromJson<DateTime>(json['dataHora']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      sincronizado: serializer.fromJson<bool>(json['sincronizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idCliente': serializer.toJson<String>(idCliente),
      'tipo': serializer.toJson<String>(tipo),
      'resultado': serializer.toJson<String>(resultado),
      'observacao': serializer.toJson<String?>(observacao),
      'dataHora': serializer.toJson<DateTime>(dataHora),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'sincronizado': serializer.toJson<bool>(sincronizado),
    };
  }

  RegistrosTableData copyWith(
          {String? id,
          String? idCliente,
          String? tipo,
          String? resultado,
          Value<String?> observacao = const Value.absent(),
          DateTime? dataHora,
          DateTime? atualizadoEm,
          bool? sincronizado}) =>
      RegistrosTableData(
        id: id ?? this.id,
        idCliente: idCliente ?? this.idCliente,
        tipo: tipo ?? this.tipo,
        resultado: resultado ?? this.resultado,
        observacao: observacao.present ? observacao.value : this.observacao,
        dataHora: dataHora ?? this.dataHora,
        atualizadoEm: atualizadoEm ?? this.atualizadoEm,
        sincronizado: sincronizado ?? this.sincronizado,
      );
  RegistrosTableData copyWithCompanion(RegistrosTableCompanion data) {
    return RegistrosTableData(
      id: data.id.present ? data.id.value : this.id,
      idCliente: data.idCliente.present ? data.idCliente.value : this.idCliente,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      resultado: data.resultado.present ? data.resultado.value : this.resultado,
      observacao:
          data.observacao.present ? data.observacao.value : this.observacao,
      dataHora: data.dataHora.present ? data.dataHora.value : this.dataHora,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      sincronizado: data.sincronizado.present
          ? data.sincronizado.value
          : this.sincronizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosTableData(')
          ..write('id: $id, ')
          ..write('idCliente: $idCliente, ')
          ..write('tipo: $tipo, ')
          ..write('resultado: $resultado, ')
          ..write('observacao: $observacao, ')
          ..write('dataHora: $dataHora, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('sincronizado: $sincronizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idCliente, tipo, resultado, observacao,
      dataHora, atualizadoEm, sincronizado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistrosTableData &&
          other.id == this.id &&
          other.idCliente == this.idCliente &&
          other.tipo == this.tipo &&
          other.resultado == this.resultado &&
          other.observacao == this.observacao &&
          other.dataHora == this.dataHora &&
          other.atualizadoEm == this.atualizadoEm &&
          other.sincronizado == this.sincronizado);
}

class RegistrosTableCompanion extends UpdateCompanion<RegistrosTableData> {
  final Value<String> id;
  final Value<String> idCliente;
  final Value<String> tipo;
  final Value<String> resultado;
  final Value<String?> observacao;
  final Value<DateTime> dataHora;
  final Value<DateTime> atualizadoEm;
  final Value<bool> sincronizado;
  final Value<int> rowid;
  const RegistrosTableCompanion({
    this.id = const Value.absent(),
    this.idCliente = const Value.absent(),
    this.tipo = const Value.absent(),
    this.resultado = const Value.absent(),
    this.observacao = const Value.absent(),
    this.dataHora = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.sincronizado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegistrosTableCompanion.insert({
    required String id,
    required String idCliente,
    required String tipo,
    required String resultado,
    this.observacao = const Value.absent(),
    required DateTime dataHora,
    required DateTime atualizadoEm,
    this.sincronizado = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        idCliente = Value(idCliente),
        tipo = Value(tipo),
        resultado = Value(resultado),
        dataHora = Value(dataHora),
        atualizadoEm = Value(atualizadoEm);
  static Insertable<RegistrosTableData> custom({
    Expression<String>? id,
    Expression<String>? idCliente,
    Expression<String>? tipo,
    Expression<String>? resultado,
    Expression<String>? observacao,
    Expression<DateTime>? dataHora,
    Expression<DateTime>? atualizadoEm,
    Expression<bool>? sincronizado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idCliente != null) 'id_cliente': idCliente,
      if (tipo != null) 'tipo': tipo,
      if (resultado != null) 'resultado': resultado,
      if (observacao != null) 'observacao': observacao,
      if (dataHora != null) 'data_hora': dataHora,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (sincronizado != null) 'sincronizado': sincronizado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegistrosTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? idCliente,
      Value<String>? tipo,
      Value<String>? resultado,
      Value<String?>? observacao,
      Value<DateTime>? dataHora,
      Value<DateTime>? atualizadoEm,
      Value<bool>? sincronizado,
      Value<int>? rowid}) {
    return RegistrosTableCompanion(
      id: id ?? this.id,
      idCliente: idCliente ?? this.idCliente,
      tipo: tipo ?? this.tipo,
      resultado: resultado ?? this.resultado,
      observacao: observacao ?? this.observacao,
      dataHora: dataHora ?? this.dataHora,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      sincronizado: sincronizado ?? this.sincronizado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idCliente.present) {
      map['id_cliente'] = Variable<String>(idCliente.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (resultado.present) {
      map['resultado'] = Variable<String>(resultado.value);
    }
    if (observacao.present) {
      map['observacao'] = Variable<String>(observacao.value);
    }
    if (dataHora.present) {
      map['data_hora'] = Variable<DateTime>(dataHora.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (sincronizado.present) {
      map['sincronizado'] = Variable<bool>(sincronizado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosTableCompanion(')
          ..write('id: $id, ')
          ..write('idCliente: $idCliente, ')
          ..write('tipo: $tipo, ')
          ..write('resultado: $resultado, ')
          ..write('observacao: $observacao, ')
          ..write('dataHora: $dataHora, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('sincronizado: $sincronizado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LembretesTableTable extends LembretesTable
    with TableInfo<$LembretesTableTable, LembretesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LembretesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idClienteMeta =
      const VerificationMeta('idCliente');
  @override
  late final GeneratedColumn<String> idCliente = GeneratedColumn<String>(
      'id_cliente', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
      'titulo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descricaoMeta =
      const VerificationMeta('descricao');
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
      'descricao', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dataHoraMeta =
      const VerificationMeta('dataHora');
  @override
  late final GeneratedColumn<DateTime> dataHora = GeneratedColumn<DateTime>(
      'data_hora', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _concluidoMeta =
      const VerificationMeta('concluido');
  @override
  late final GeneratedColumn<bool> concluido = GeneratedColumn<bool>(
      'concluido', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("concluido" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _atualizadoEmMeta =
      const VerificationMeta('atualizadoEm');
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
      'atualizado_em', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _sincronizadoMeta =
      const VerificationMeta('sincronizado');
  @override
  late final GeneratedColumn<bool> sincronizado = GeneratedColumn<bool>(
      'sincronizado', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sincronizado" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        idCliente,
        titulo,
        descricao,
        dataHora,
        concluido,
        atualizadoEm,
        sincronizado
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lembretes_table';
  @override
  VerificationContext validateIntegrity(Insertable<LembretesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('id_cliente')) {
      context.handle(_idClienteMeta,
          idCliente.isAcceptableOrUnknown(data['id_cliente']!, _idClienteMeta));
    } else if (isInserting) {
      context.missing(_idClienteMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(_tituloMeta,
          titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta));
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(_descricaoMeta,
          descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta));
    }
    if (data.containsKey('data_hora')) {
      context.handle(_dataHoraMeta,
          dataHora.isAcceptableOrUnknown(data['data_hora']!, _dataHoraMeta));
    } else if (isInserting) {
      context.missing(_dataHoraMeta);
    }
    if (data.containsKey('concluido')) {
      context.handle(_concluidoMeta,
          concluido.isAcceptableOrUnknown(data['concluido']!, _concluidoMeta));
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
          _atualizadoEmMeta,
          atualizadoEm.isAcceptableOrUnknown(
              data['atualizado_em']!, _atualizadoEmMeta));
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('sincronizado')) {
      context.handle(
          _sincronizadoMeta,
          sincronizado.isAcceptableOrUnknown(
              data['sincronizado']!, _sincronizadoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LembretesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LembretesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      idCliente: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id_cliente'])!,
      titulo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}titulo'])!,
      descricao: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}descricao']),
      dataHora: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}data_hora'])!,
      concluido: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}concluido'])!,
      atualizadoEm: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}atualizado_em'])!,
      sincronizado: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sincronizado'])!,
    );
  }

  @override
  $LembretesTableTable createAlias(String alias) {
    return $LembretesTableTable(attachedDatabase, alias);
  }
}

class LembretesTableData extends DataClass
    implements Insertable<LembretesTableData> {
  final String id;
  final String idCliente;
  final String titulo;
  final String? descricao;
  final DateTime dataHora;
  final bool concluido;
  final DateTime atualizadoEm;
  final bool sincronizado;
  const LembretesTableData(
      {required this.id,
      required this.idCliente,
      required this.titulo,
      this.descricao,
      required this.dataHora,
      required this.concluido,
      required this.atualizadoEm,
      required this.sincronizado});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['id_cliente'] = Variable<String>(idCliente);
    map['titulo'] = Variable<String>(titulo);
    if (!nullToAbsent || descricao != null) {
      map['descricao'] = Variable<String>(descricao);
    }
    map['data_hora'] = Variable<DateTime>(dataHora);
    map['concluido'] = Variable<bool>(concluido);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    map['sincronizado'] = Variable<bool>(sincronizado);
    return map;
  }

  LembretesTableCompanion toCompanion(bool nullToAbsent) {
    return LembretesTableCompanion(
      id: Value(id),
      idCliente: Value(idCliente),
      titulo: Value(titulo),
      descricao: descricao == null && nullToAbsent
          ? const Value.absent()
          : Value(descricao),
      dataHora: Value(dataHora),
      concluido: Value(concluido),
      atualizadoEm: Value(atualizadoEm),
      sincronizado: Value(sincronizado),
    );
  }

  factory LembretesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LembretesTableData(
      id: serializer.fromJson<String>(json['id']),
      idCliente: serializer.fromJson<String>(json['idCliente']),
      titulo: serializer.fromJson<String>(json['titulo']),
      descricao: serializer.fromJson<String?>(json['descricao']),
      dataHora: serializer.fromJson<DateTime>(json['dataHora']),
      concluido: serializer.fromJson<bool>(json['concluido']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      sincronizado: serializer.fromJson<bool>(json['sincronizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idCliente': serializer.toJson<String>(idCliente),
      'titulo': serializer.toJson<String>(titulo),
      'descricao': serializer.toJson<String?>(descricao),
      'dataHora': serializer.toJson<DateTime>(dataHora),
      'concluido': serializer.toJson<bool>(concluido),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'sincronizado': serializer.toJson<bool>(sincronizado),
    };
  }

  LembretesTableData copyWith(
          {String? id,
          String? idCliente,
          String? titulo,
          Value<String?> descricao = const Value.absent(),
          DateTime? dataHora,
          bool? concluido,
          DateTime? atualizadoEm,
          bool? sincronizado}) =>
      LembretesTableData(
        id: id ?? this.id,
        idCliente: idCliente ?? this.idCliente,
        titulo: titulo ?? this.titulo,
        descricao: descricao.present ? descricao.value : this.descricao,
        dataHora: dataHora ?? this.dataHora,
        concluido: concluido ?? this.concluido,
        atualizadoEm: atualizadoEm ?? this.atualizadoEm,
        sincronizado: sincronizado ?? this.sincronizado,
      );
  LembretesTableData copyWithCompanion(LembretesTableCompanion data) {
    return LembretesTableData(
      id: data.id.present ? data.id.value : this.id,
      idCliente: data.idCliente.present ? data.idCliente.value : this.idCliente,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      dataHora: data.dataHora.present ? data.dataHora.value : this.dataHora,
      concluido: data.concluido.present ? data.concluido.value : this.concluido,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      sincronizado: data.sincronizado.present
          ? data.sincronizado.value
          : this.sincronizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LembretesTableData(')
          ..write('id: $id, ')
          ..write('idCliente: $idCliente, ')
          ..write('titulo: $titulo, ')
          ..write('descricao: $descricao, ')
          ..write('dataHora: $dataHora, ')
          ..write('concluido: $concluido, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('sincronizado: $sincronizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idCliente, titulo, descricao, dataHora,
      concluido, atualizadoEm, sincronizado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LembretesTableData &&
          other.id == this.id &&
          other.idCliente == this.idCliente &&
          other.titulo == this.titulo &&
          other.descricao == this.descricao &&
          other.dataHora == this.dataHora &&
          other.concluido == this.concluido &&
          other.atualizadoEm == this.atualizadoEm &&
          other.sincronizado == this.sincronizado);
}

class LembretesTableCompanion extends UpdateCompanion<LembretesTableData> {
  final Value<String> id;
  final Value<String> idCliente;
  final Value<String> titulo;
  final Value<String?> descricao;
  final Value<DateTime> dataHora;
  final Value<bool> concluido;
  final Value<DateTime> atualizadoEm;
  final Value<bool> sincronizado;
  final Value<int> rowid;
  const LembretesTableCompanion({
    this.id = const Value.absent(),
    this.idCliente = const Value.absent(),
    this.titulo = const Value.absent(),
    this.descricao = const Value.absent(),
    this.dataHora = const Value.absent(),
    this.concluido = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.sincronizado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LembretesTableCompanion.insert({
    required String id,
    required String idCliente,
    required String titulo,
    this.descricao = const Value.absent(),
    required DateTime dataHora,
    this.concluido = const Value.absent(),
    required DateTime atualizadoEm,
    this.sincronizado = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        idCliente = Value(idCliente),
        titulo = Value(titulo),
        dataHora = Value(dataHora),
        atualizadoEm = Value(atualizadoEm);
  static Insertable<LembretesTableData> custom({
    Expression<String>? id,
    Expression<String>? idCliente,
    Expression<String>? titulo,
    Expression<String>? descricao,
    Expression<DateTime>? dataHora,
    Expression<bool>? concluido,
    Expression<DateTime>? atualizadoEm,
    Expression<bool>? sincronizado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idCliente != null) 'id_cliente': idCliente,
      if (titulo != null) 'titulo': titulo,
      if (descricao != null) 'descricao': descricao,
      if (dataHora != null) 'data_hora': dataHora,
      if (concluido != null) 'concluido': concluido,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (sincronizado != null) 'sincronizado': sincronizado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LembretesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? idCliente,
      Value<String>? titulo,
      Value<String?>? descricao,
      Value<DateTime>? dataHora,
      Value<bool>? concluido,
      Value<DateTime>? atualizadoEm,
      Value<bool>? sincronizado,
      Value<int>? rowid}) {
    return LembretesTableCompanion(
      id: id ?? this.id,
      idCliente: idCliente ?? this.idCliente,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      dataHora: dataHora ?? this.dataHora,
      concluido: concluido ?? this.concluido,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      sincronizado: sincronizado ?? this.sincronizado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idCliente.present) {
      map['id_cliente'] = Variable<String>(idCliente.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (dataHora.present) {
      map['data_hora'] = Variable<DateTime>(dataHora.value);
    }
    if (concluido.present) {
      map['concluido'] = Variable<bool>(concluido.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (sincronizado.present) {
      map['sincronizado'] = Variable<bool>(sincronizado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LembretesTableCompanion(')
          ..write('id: $id, ')
          ..write('idCliente: $idCliente, ')
          ..write('titulo: $titulo, ')
          ..write('descricao: $descricao, ')
          ..write('dataHora: $dataHora, ')
          ..write('concluido: $concluido, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('sincronizado: $sincronizado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BancoLocal extends GeneratedDatabase {
  _$BancoLocal(QueryExecutor e) : super(e);
  $BancoLocalManager get managers => $BancoLocalManager(this);
  late final $ClientesTableTable clientesTable = $ClientesTableTable(this);
  late final $RegistrosTableTable registrosTable = $RegistrosTableTable(this);
  late final $LembretesTableTable lembretesTable = $LembretesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [clientesTable, registrosTable, lembretesTable];
}

typedef $$ClientesTableTableCreateCompanionBuilder = ClientesTableCompanion
    Function({
  required String id,
  required String razaoSocial,
  required String nomeFantasia,
  required String cnpj,
  required String cidade,
  required String whatsapp,
  Value<String?> telefone,
  Value<String?> endereco,
  required String tipoAtendimento,
  required String periodicidadeTipo,
  required String periodicidadeValor,
  required DateTime proximoContato,
  Value<bool> ativo,
  required DateTime atualizadoEm,
  Value<bool> sincronizado,
  Value<int> rowid,
});
typedef $$ClientesTableTableUpdateCompanionBuilder = ClientesTableCompanion
    Function({
  Value<String> id,
  Value<String> razaoSocial,
  Value<String> nomeFantasia,
  Value<String> cnpj,
  Value<String> cidade,
  Value<String> whatsapp,
  Value<String?> telefone,
  Value<String?> endereco,
  Value<String> tipoAtendimento,
  Value<String> periodicidadeTipo,
  Value<String> periodicidadeValor,
  Value<DateTime> proximoContato,
  Value<bool> ativo,
  Value<DateTime> atualizadoEm,
  Value<bool> sincronizado,
  Value<int> rowid,
});

class $$ClientesTableTableFilterComposer
    extends Composer<_$BancoLocal, $ClientesTableTable> {
  $$ClientesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get razaoSocial => $composableBuilder(
      column: $table.razaoSocial, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nomeFantasia => $composableBuilder(
      column: $table.nomeFantasia, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cnpj => $composableBuilder(
      column: $table.cnpj, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cidade => $composableBuilder(
      column: $table.cidade, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get whatsapp => $composableBuilder(
      column: $table.whatsapp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get telefone => $composableBuilder(
      column: $table.telefone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endereco => $composableBuilder(
      column: $table.endereco, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tipoAtendimento => $composableBuilder(
      column: $table.tipoAtendimento,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get periodicidadeTipo => $composableBuilder(
      column: $table.periodicidadeTipo,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get periodicidadeValor => $composableBuilder(
      column: $table.periodicidadeValor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get proximoContato => $composableBuilder(
      column: $table.proximoContato,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get ativo => $composableBuilder(
      column: $table.ativo, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado, builder: (column) => ColumnFilters(column));
}

class $$ClientesTableTableOrderingComposer
    extends Composer<_$BancoLocal, $ClientesTableTable> {
  $$ClientesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get razaoSocial => $composableBuilder(
      column: $table.razaoSocial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nomeFantasia => $composableBuilder(
      column: $table.nomeFantasia,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cnpj => $composableBuilder(
      column: $table.cnpj, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cidade => $composableBuilder(
      column: $table.cidade, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get whatsapp => $composableBuilder(
      column: $table.whatsapp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get telefone => $composableBuilder(
      column: $table.telefone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endereco => $composableBuilder(
      column: $table.endereco, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipoAtendimento => $composableBuilder(
      column: $table.tipoAtendimento,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get periodicidadeTipo => $composableBuilder(
      column: $table.periodicidadeTipo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get periodicidadeValor => $composableBuilder(
      column: $table.periodicidadeValor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get proximoContato => $composableBuilder(
      column: $table.proximoContato,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get ativo => $composableBuilder(
      column: $table.ativo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado,
      builder: (column) => ColumnOrderings(column));
}

class $$ClientesTableTableAnnotationComposer
    extends Composer<_$BancoLocal, $ClientesTableTable> {
  $$ClientesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get razaoSocial => $composableBuilder(
      column: $table.razaoSocial, builder: (column) => column);

  GeneratedColumn<String> get nomeFantasia => $composableBuilder(
      column: $table.nomeFantasia, builder: (column) => column);

  GeneratedColumn<String> get cnpj =>
      $composableBuilder(column: $table.cnpj, builder: (column) => column);

  GeneratedColumn<String> get cidade =>
      $composableBuilder(column: $table.cidade, builder: (column) => column);

  GeneratedColumn<String> get whatsapp =>
      $composableBuilder(column: $table.whatsapp, builder: (column) => column);

  GeneratedColumn<String> get telefone =>
      $composableBuilder(column: $table.telefone, builder: (column) => column);

  GeneratedColumn<String> get endereco =>
      $composableBuilder(column: $table.endereco, builder: (column) => column);

  GeneratedColumn<String> get tipoAtendimento => $composableBuilder(
      column: $table.tipoAtendimento, builder: (column) => column);

  GeneratedColumn<String> get periodicidadeTipo => $composableBuilder(
      column: $table.periodicidadeTipo, builder: (column) => column);

  GeneratedColumn<String> get periodicidadeValor => $composableBuilder(
      column: $table.periodicidadeValor, builder: (column) => column);

  GeneratedColumn<DateTime> get proximoContato => $composableBuilder(
      column: $table.proximoContato, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm, builder: (column) => column);

  GeneratedColumn<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado, builder: (column) => column);
}

class $$ClientesTableTableTableManager extends RootTableManager<
    _$BancoLocal,
    $ClientesTableTable,
    ClientesTableData,
    $$ClientesTableTableFilterComposer,
    $$ClientesTableTableOrderingComposer,
    $$ClientesTableTableAnnotationComposer,
    $$ClientesTableTableCreateCompanionBuilder,
    $$ClientesTableTableUpdateCompanionBuilder,
    (
      ClientesTableData,
      BaseReferences<_$BancoLocal, $ClientesTableTable, ClientesTableData>
    ),
    ClientesTableData,
    PrefetchHooks Function()> {
  $$ClientesTableTableTableManager(_$BancoLocal db, $ClientesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> razaoSocial = const Value.absent(),
            Value<String> nomeFantasia = const Value.absent(),
            Value<String> cnpj = const Value.absent(),
            Value<String> cidade = const Value.absent(),
            Value<String> whatsapp = const Value.absent(),
            Value<String?> telefone = const Value.absent(),
            Value<String?> endereco = const Value.absent(),
            Value<String> tipoAtendimento = const Value.absent(),
            Value<String> periodicidadeTipo = const Value.absent(),
            Value<String> periodicidadeValor = const Value.absent(),
            Value<DateTime> proximoContato = const Value.absent(),
            Value<bool> ativo = const Value.absent(),
            Value<DateTime> atualizadoEm = const Value.absent(),
            Value<bool> sincronizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClientesTableCompanion(
            id: id,
            razaoSocial: razaoSocial,
            nomeFantasia: nomeFantasia,
            cnpj: cnpj,
            cidade: cidade,
            whatsapp: whatsapp,
            telefone: telefone,
            endereco: endereco,
            tipoAtendimento: tipoAtendimento,
            periodicidadeTipo: periodicidadeTipo,
            periodicidadeValor: periodicidadeValor,
            proximoContato: proximoContato,
            ativo: ativo,
            atualizadoEm: atualizadoEm,
            sincronizado: sincronizado,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String razaoSocial,
            required String nomeFantasia,
            required String cnpj,
            required String cidade,
            required String whatsapp,
            Value<String?> telefone = const Value.absent(),
            Value<String?> endereco = const Value.absent(),
            required String tipoAtendimento,
            required String periodicidadeTipo,
            required String periodicidadeValor,
            required DateTime proximoContato,
            Value<bool> ativo = const Value.absent(),
            required DateTime atualizadoEm,
            Value<bool> sincronizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClientesTableCompanion.insert(
            id: id,
            razaoSocial: razaoSocial,
            nomeFantasia: nomeFantasia,
            cnpj: cnpj,
            cidade: cidade,
            whatsapp: whatsapp,
            telefone: telefone,
            endereco: endereco,
            tipoAtendimento: tipoAtendimento,
            periodicidadeTipo: periodicidadeTipo,
            periodicidadeValor: periodicidadeValor,
            proximoContato: proximoContato,
            ativo: ativo,
            atualizadoEm: atualizadoEm,
            sincronizado: sincronizado,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ClientesTableTableProcessedTableManager = ProcessedTableManager<
    _$BancoLocal,
    $ClientesTableTable,
    ClientesTableData,
    $$ClientesTableTableFilterComposer,
    $$ClientesTableTableOrderingComposer,
    $$ClientesTableTableAnnotationComposer,
    $$ClientesTableTableCreateCompanionBuilder,
    $$ClientesTableTableUpdateCompanionBuilder,
    (
      ClientesTableData,
      BaseReferences<_$BancoLocal, $ClientesTableTable, ClientesTableData>
    ),
    ClientesTableData,
    PrefetchHooks Function()>;
typedef $$RegistrosTableTableCreateCompanionBuilder = RegistrosTableCompanion
    Function({
  required String id,
  required String idCliente,
  required String tipo,
  required String resultado,
  Value<String?> observacao,
  required DateTime dataHora,
  required DateTime atualizadoEm,
  Value<bool> sincronizado,
  Value<int> rowid,
});
typedef $$RegistrosTableTableUpdateCompanionBuilder = RegistrosTableCompanion
    Function({
  Value<String> id,
  Value<String> idCliente,
  Value<String> tipo,
  Value<String> resultado,
  Value<String?> observacao,
  Value<DateTime> dataHora,
  Value<DateTime> atualizadoEm,
  Value<bool> sincronizado,
  Value<int> rowid,
});

class $$RegistrosTableTableFilterComposer
    extends Composer<_$BancoLocal, $RegistrosTableTable> {
  $$RegistrosTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idCliente => $composableBuilder(
      column: $table.idCliente, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resultado => $composableBuilder(
      column: $table.resultado, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get observacao => $composableBuilder(
      column: $table.observacao, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dataHora => $composableBuilder(
      column: $table.dataHora, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado, builder: (column) => ColumnFilters(column));
}

class $$RegistrosTableTableOrderingComposer
    extends Composer<_$BancoLocal, $RegistrosTableTable> {
  $$RegistrosTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idCliente => $composableBuilder(
      column: $table.idCliente, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resultado => $composableBuilder(
      column: $table.resultado, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get observacao => $composableBuilder(
      column: $table.observacao, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dataHora => $composableBuilder(
      column: $table.dataHora, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado,
      builder: (column) => ColumnOrderings(column));
}

class $$RegistrosTableTableAnnotationComposer
    extends Composer<_$BancoLocal, $RegistrosTableTable> {
  $$RegistrosTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idCliente =>
      $composableBuilder(column: $table.idCliente, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get resultado =>
      $composableBuilder(column: $table.resultado, builder: (column) => column);

  GeneratedColumn<String> get observacao => $composableBuilder(
      column: $table.observacao, builder: (column) => column);

  GeneratedColumn<DateTime> get dataHora =>
      $composableBuilder(column: $table.dataHora, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm, builder: (column) => column);

  GeneratedColumn<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado, builder: (column) => column);
}

class $$RegistrosTableTableTableManager extends RootTableManager<
    _$BancoLocal,
    $RegistrosTableTable,
    RegistrosTableData,
    $$RegistrosTableTableFilterComposer,
    $$RegistrosTableTableOrderingComposer,
    $$RegistrosTableTableAnnotationComposer,
    $$RegistrosTableTableCreateCompanionBuilder,
    $$RegistrosTableTableUpdateCompanionBuilder,
    (
      RegistrosTableData,
      BaseReferences<_$BancoLocal, $RegistrosTableTable, RegistrosTableData>
    ),
    RegistrosTableData,
    PrefetchHooks Function()> {
  $$RegistrosTableTableTableManager(_$BancoLocal db, $RegistrosTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> idCliente = const Value.absent(),
            Value<String> tipo = const Value.absent(),
            Value<String> resultado = const Value.absent(),
            Value<String?> observacao = const Value.absent(),
            Value<DateTime> dataHora = const Value.absent(),
            Value<DateTime> atualizadoEm = const Value.absent(),
            Value<bool> sincronizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RegistrosTableCompanion(
            id: id,
            idCliente: idCliente,
            tipo: tipo,
            resultado: resultado,
            observacao: observacao,
            dataHora: dataHora,
            atualizadoEm: atualizadoEm,
            sincronizado: sincronizado,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String idCliente,
            required String tipo,
            required String resultado,
            Value<String?> observacao = const Value.absent(),
            required DateTime dataHora,
            required DateTime atualizadoEm,
            Value<bool> sincronizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RegistrosTableCompanion.insert(
            id: id,
            idCliente: idCliente,
            tipo: tipo,
            resultado: resultado,
            observacao: observacao,
            dataHora: dataHora,
            atualizadoEm: atualizadoEm,
            sincronizado: sincronizado,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RegistrosTableTableProcessedTableManager = ProcessedTableManager<
    _$BancoLocal,
    $RegistrosTableTable,
    RegistrosTableData,
    $$RegistrosTableTableFilterComposer,
    $$RegistrosTableTableOrderingComposer,
    $$RegistrosTableTableAnnotationComposer,
    $$RegistrosTableTableCreateCompanionBuilder,
    $$RegistrosTableTableUpdateCompanionBuilder,
    (
      RegistrosTableData,
      BaseReferences<_$BancoLocal, $RegistrosTableTable, RegistrosTableData>
    ),
    RegistrosTableData,
    PrefetchHooks Function()>;
typedef $$LembretesTableTableCreateCompanionBuilder = LembretesTableCompanion
    Function({
  required String id,
  required String idCliente,
  required String titulo,
  Value<String?> descricao,
  required DateTime dataHora,
  Value<bool> concluido,
  required DateTime atualizadoEm,
  Value<bool> sincronizado,
  Value<int> rowid,
});
typedef $$LembretesTableTableUpdateCompanionBuilder = LembretesTableCompanion
    Function({
  Value<String> id,
  Value<String> idCliente,
  Value<String> titulo,
  Value<String?> descricao,
  Value<DateTime> dataHora,
  Value<bool> concluido,
  Value<DateTime> atualizadoEm,
  Value<bool> sincronizado,
  Value<int> rowid,
});

class $$LembretesTableTableFilterComposer
    extends Composer<_$BancoLocal, $LembretesTableTable> {
  $$LembretesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idCliente => $composableBuilder(
      column: $table.idCliente, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titulo => $composableBuilder(
      column: $table.titulo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descricao => $composableBuilder(
      column: $table.descricao, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dataHora => $composableBuilder(
      column: $table.dataHora, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get concluido => $composableBuilder(
      column: $table.concluido, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado, builder: (column) => ColumnFilters(column));
}

class $$LembretesTableTableOrderingComposer
    extends Composer<_$BancoLocal, $LembretesTableTable> {
  $$LembretesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idCliente => $composableBuilder(
      column: $table.idCliente, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titulo => $composableBuilder(
      column: $table.titulo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descricao => $composableBuilder(
      column: $table.descricao, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dataHora => $composableBuilder(
      column: $table.dataHora, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get concluido => $composableBuilder(
      column: $table.concluido, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado,
      builder: (column) => ColumnOrderings(column));
}

class $$LembretesTableTableAnnotationComposer
    extends Composer<_$BancoLocal, $LembretesTableTable> {
  $$LembretesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idCliente =>
      $composableBuilder(column: $table.idCliente, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<DateTime> get dataHora =>
      $composableBuilder(column: $table.dataHora, builder: (column) => column);

  GeneratedColumn<bool> get concluido =>
      $composableBuilder(column: $table.concluido, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
      column: $table.atualizadoEm, builder: (column) => column);

  GeneratedColumn<bool> get sincronizado => $composableBuilder(
      column: $table.sincronizado, builder: (column) => column);
}

class $$LembretesTableTableTableManager extends RootTableManager<
    _$BancoLocal,
    $LembretesTableTable,
    LembretesTableData,
    $$LembretesTableTableFilterComposer,
    $$LembretesTableTableOrderingComposer,
    $$LembretesTableTableAnnotationComposer,
    $$LembretesTableTableCreateCompanionBuilder,
    $$LembretesTableTableUpdateCompanionBuilder,
    (
      LembretesTableData,
      BaseReferences<_$BancoLocal, $LembretesTableTable, LembretesTableData>
    ),
    LembretesTableData,
    PrefetchHooks Function()> {
  $$LembretesTableTableTableManager(_$BancoLocal db, $LembretesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LembretesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LembretesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LembretesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> idCliente = const Value.absent(),
            Value<String> titulo = const Value.absent(),
            Value<String?> descricao = const Value.absent(),
            Value<DateTime> dataHora = const Value.absent(),
            Value<bool> concluido = const Value.absent(),
            Value<DateTime> atualizadoEm = const Value.absent(),
            Value<bool> sincronizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LembretesTableCompanion(
            id: id,
            idCliente: idCliente,
            titulo: titulo,
            descricao: descricao,
            dataHora: dataHora,
            concluido: concluido,
            atualizadoEm: atualizadoEm,
            sincronizado: sincronizado,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String idCliente,
            required String titulo,
            Value<String?> descricao = const Value.absent(),
            required DateTime dataHora,
            Value<bool> concluido = const Value.absent(),
            required DateTime atualizadoEm,
            Value<bool> sincronizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LembretesTableCompanion.insert(
            id: id,
            idCliente: idCliente,
            titulo: titulo,
            descricao: descricao,
            dataHora: dataHora,
            concluido: concluido,
            atualizadoEm: atualizadoEm,
            sincronizado: sincronizado,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LembretesTableTableProcessedTableManager = ProcessedTableManager<
    _$BancoLocal,
    $LembretesTableTable,
    LembretesTableData,
    $$LembretesTableTableFilterComposer,
    $$LembretesTableTableOrderingComposer,
    $$LembretesTableTableAnnotationComposer,
    $$LembretesTableTableCreateCompanionBuilder,
    $$LembretesTableTableUpdateCompanionBuilder,
    (
      LembretesTableData,
      BaseReferences<_$BancoLocal, $LembretesTableTable, LembretesTableData>
    ),
    LembretesTableData,
    PrefetchHooks Function()>;

class $BancoLocalManager {
  final _$BancoLocal _db;
  $BancoLocalManager(this._db);
  $$ClientesTableTableTableManager get clientesTable =>
      $$ClientesTableTableTableManager(_db, _db.clientesTable);
  $$RegistrosTableTableTableManager get registrosTable =>
      $$RegistrosTableTableTableManager(_db, _db.registrosTable);
  $$LembretesTableTableTableManager get lembretesTable =>
      $$LembretesTableTableTableManager(_db, _db.lembretesTable);
}
