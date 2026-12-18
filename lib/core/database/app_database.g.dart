// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LicensesTable extends Licenses with TableInfo<$LicensesTable, License> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LicensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceUrlMeta = const VerificationMeta(
    'referenceUrl',
  );
  @override
  late final GeneratedColumn<String> referenceUrl = GeneratedColumn<String>(
    'reference_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _termsSummaryMeta = const VerificationMeta(
    'termsSummary',
  );
  @override
  late final GeneratedColumn<String> termsSummary = GeneratedColumn<String>(
    'terms_summary',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _redistributionOkMeta = const VerificationMeta(
    'redistributionOk',
  );
  @override
  late final GeneratedColumn<bool> redistributionOk = GeneratedColumn<bool>(
    'redistribution_ok',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("redistribution_ok" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    referenceUrl,
    termsSummary,
    redistributionOk,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'licenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<License> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('reference_url')) {
      context.handle(
        _referenceUrlMeta,
        referenceUrl.isAcceptableOrUnknown(
          data['reference_url']!,
          _referenceUrlMeta,
        ),
      );
    }
    if (data.containsKey('terms_summary')) {
      context.handle(
        _termsSummaryMeta,
        termsSummary.isAcceptableOrUnknown(
          data['terms_summary']!,
          _termsSummaryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_termsSummaryMeta);
    }
    if (data.containsKey('redistribution_ok')) {
      context.handle(
        _redistributionOkMeta,
        redistributionOk.isAcceptableOrUnknown(
          data['redistribution_ok']!,
          _redistributionOkMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {name},
  ];
  @override
  License map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return License(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      referenceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_url'],
      ),
      termsSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}terms_summary'],
      )!,
      redistributionOk: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}redistribution_ok'],
      )!,
    );
  }

  @override
  $LicensesTable createAlias(String alias) {
    return $LicensesTable(attachedDatabase, alias);
  }
}

class License extends DataClass implements Insertable<License> {
  final int id;
  final String name;
  final String? referenceUrl;
  final String termsSummary;
  final bool redistributionOk;
  const License({
    required this.id,
    required this.name,
    this.referenceUrl,
    required this.termsSummary,
    required this.redistributionOk,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || referenceUrl != null) {
      map['reference_url'] = Variable<String>(referenceUrl);
    }
    map['terms_summary'] = Variable<String>(termsSummary);
    map['redistribution_ok'] = Variable<bool>(redistributionOk);
    return map;
  }

  LicensesCompanion toCompanion(bool nullToAbsent) {
    return LicensesCompanion(
      id: Value(id),
      name: Value(name),
      referenceUrl: referenceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceUrl),
      termsSummary: Value(termsSummary),
      redistributionOk: Value(redistributionOk),
    );
  }

  factory License.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return License(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      referenceUrl: serializer.fromJson<String?>(json['referenceUrl']),
      termsSummary: serializer.fromJson<String>(json['termsSummary']),
      redistributionOk: serializer.fromJson<bool>(json['redistributionOk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'referenceUrl': serializer.toJson<String?>(referenceUrl),
      'termsSummary': serializer.toJson<String>(termsSummary),
      'redistributionOk': serializer.toJson<bool>(redistributionOk),
    };
  }

  License copyWith({
    int? id,
    String? name,
    Value<String?> referenceUrl = const Value.absent(),
    String? termsSummary,
    bool? redistributionOk,
  }) => License(
    id: id ?? this.id,
    name: name ?? this.name,
    referenceUrl: referenceUrl.present ? referenceUrl.value : this.referenceUrl,
    termsSummary: termsSummary ?? this.termsSummary,
    redistributionOk: redistributionOk ?? this.redistributionOk,
  );
  License copyWithCompanion(LicensesCompanion data) {
    return License(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      referenceUrl: data.referenceUrl.present
          ? data.referenceUrl.value
          : this.referenceUrl,
      termsSummary: data.termsSummary.present
          ? data.termsSummary.value
          : this.termsSummary,
      redistributionOk: data.redistributionOk.present
          ? data.redistributionOk.value
          : this.redistributionOk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('License(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('referenceUrl: $referenceUrl, ')
          ..write('termsSummary: $termsSummary, ')
          ..write('redistributionOk: $redistributionOk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, referenceUrl, termsSummary, redistributionOk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is License &&
          other.id == this.id &&
          other.name == this.name &&
          other.referenceUrl == this.referenceUrl &&
          other.termsSummary == this.termsSummary &&
          other.redistributionOk == this.redistributionOk);
}

class LicensesCompanion extends UpdateCompanion<License> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> referenceUrl;
  final Value<String> termsSummary;
  final Value<bool> redistributionOk;
  const LicensesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.referenceUrl = const Value.absent(),
    this.termsSummary = const Value.absent(),
    this.redistributionOk = const Value.absent(),
  });
  LicensesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.referenceUrl = const Value.absent(),
    required String termsSummary,
    this.redistributionOk = const Value.absent(),
  }) : name = Value(name),
       termsSummary = Value(termsSummary);
  static Insertable<License> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? referenceUrl,
    Expression<String>? termsSummary,
    Expression<bool>? redistributionOk,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (referenceUrl != null) 'reference_url': referenceUrl,
      if (termsSummary != null) 'terms_summary': termsSummary,
      if (redistributionOk != null) 'redistribution_ok': redistributionOk,
    });
  }

  LicensesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? referenceUrl,
    Value<String>? termsSummary,
    Value<bool>? redistributionOk,
  }) {
    return LicensesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      referenceUrl: referenceUrl ?? this.referenceUrl,
      termsSummary: termsSummary ?? this.termsSummary,
      redistributionOk: redistributionOk ?? this.redistributionOk,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (referenceUrl.present) {
      map['reference_url'] = Variable<String>(referenceUrl.value);
    }
    if (termsSummary.present) {
      map['terms_summary'] = Variable<String>(termsSummary.value);
    }
    if (redistributionOk.present) {
      map['redistribution_ok'] = Variable<bool>(redistributionOk.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LicensesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('referenceUrl: $referenceUrl, ')
          ..write('termsSummary: $termsSummary, ')
          ..write('redistributionOk: $redistributionOk')
          ..write(')'))
        .toString();
  }
}

class $SourcesTable extends Sources with TableInfo<$SourcesTable, Source> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datasetVersionMeta = const VerificationMeta(
    'datasetVersion',
  );
  @override
  late final GeneratedColumn<String> datasetVersion = GeneratedColumn<String>(
    'dataset_version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  @override
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenseIdMeta = const VerificationMeta(
    'licenseId',
  );
  @override
  late final GeneratedColumn<int> licenseId = GeneratedColumn<int>(
    'license_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES licenses (id)',
    ),
  );
  static const VerificationMeta _attributionMeta = const VerificationMeta(
    'attribution',
  );
  @override
  late final GeneratedColumn<String> attribution = GeneratedColumn<String>(
    'attribution',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordCountsJsonMeta = const VerificationMeta(
    'recordCountsJson',
  );
  @override
  late final GeneratedColumn<String> recordCountsJson = GeneratedColumn<String>(
    'record_counts_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    url,
    datasetVersion,
    language,
    edition,
    licenseId,
    attribution,
    checksum,
    recordCountsJson,
    verifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<Source> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('dataset_version')) {
      context.handle(
        _datasetVersionMeta,
        datasetVersion.isAcceptableOrUnknown(
          data['dataset_version']!,
          _datasetVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_datasetVersionMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    }
    if (data.containsKey('license_id')) {
      context.handle(
        _licenseIdMeta,
        licenseId.isAcceptableOrUnknown(data['license_id']!, _licenseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseIdMeta);
    }
    if (data.containsKey('attribution')) {
      context.handle(
        _attributionMeta,
        attribution.isAcceptableOrUnknown(
          data['attribution']!,
          _attributionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attributionMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    }
    if (data.containsKey('record_counts_json')) {
      context.handle(
        _recordCountsJsonMeta,
        recordCountsJson.isAcceptableOrUnknown(
          data['record_counts_json']!,
          _recordCountsJsonMeta,
        ),
      );
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {name, datasetVersion},
  ];
  @override
  Source map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Source(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      datasetVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_version'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      ),
      licenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}license_id'],
      )!,
      attribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribution'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      ),
      recordCountsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_counts_json'],
      ),
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      ),
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }
}

class Source extends DataClass implements Insertable<Source> {
  final int id;
  final String name;
  final String? url;
  final String datasetVersion;
  final String language;
  final String? edition;
  final int licenseId;
  final String attribution;
  final String? checksum;
  final String? recordCountsJson;
  final DateTime? verifiedAt;
  const Source({
    required this.id,
    required this.name,
    this.url,
    required this.datasetVersion,
    required this.language,
    this.edition,
    required this.licenseId,
    required this.attribution,
    this.checksum,
    this.recordCountsJson,
    this.verifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['dataset_version'] = Variable<String>(datasetVersion);
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || edition != null) {
      map['edition'] = Variable<String>(edition);
    }
    map['license_id'] = Variable<int>(licenseId);
    map['attribution'] = Variable<String>(attribution);
    if (!nullToAbsent || checksum != null) {
      map['checksum'] = Variable<String>(checksum);
    }
    if (!nullToAbsent || recordCountsJson != null) {
      map['record_counts_json'] = Variable<String>(recordCountsJson);
    }
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<DateTime>(verifiedAt);
    }
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      name: Value(name),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      datasetVersion: Value(datasetVersion),
      language: Value(language),
      edition: edition == null && nullToAbsent
          ? const Value.absent()
          : Value(edition),
      licenseId: Value(licenseId),
      attribution: Value(attribution),
      checksum: checksum == null && nullToAbsent
          ? const Value.absent()
          : Value(checksum),
      recordCountsJson: recordCountsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(recordCountsJson),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
    );
  }

  factory Source.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Source(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String?>(json['url']),
      datasetVersion: serializer.fromJson<String>(json['datasetVersion']),
      language: serializer.fromJson<String>(json['language']),
      edition: serializer.fromJson<String?>(json['edition']),
      licenseId: serializer.fromJson<int>(json['licenseId']),
      attribution: serializer.fromJson<String>(json['attribution']),
      checksum: serializer.fromJson<String?>(json['checksum']),
      recordCountsJson: serializer.fromJson<String?>(json['recordCountsJson']),
      verifiedAt: serializer.fromJson<DateTime?>(json['verifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String?>(url),
      'datasetVersion': serializer.toJson<String>(datasetVersion),
      'language': serializer.toJson<String>(language),
      'edition': serializer.toJson<String?>(edition),
      'licenseId': serializer.toJson<int>(licenseId),
      'attribution': serializer.toJson<String>(attribution),
      'checksum': serializer.toJson<String?>(checksum),
      'recordCountsJson': serializer.toJson<String?>(recordCountsJson),
      'verifiedAt': serializer.toJson<DateTime?>(verifiedAt),
    };
  }

  Source copyWith({
    int? id,
    String? name,
    Value<String?> url = const Value.absent(),
    String? datasetVersion,
    String? language,
    Value<String?> edition = const Value.absent(),
    int? licenseId,
    String? attribution,
    Value<String?> checksum = const Value.absent(),
    Value<String?> recordCountsJson = const Value.absent(),
    Value<DateTime?> verifiedAt = const Value.absent(),
  }) => Source(
    id: id ?? this.id,
    name: name ?? this.name,
    url: url.present ? url.value : this.url,
    datasetVersion: datasetVersion ?? this.datasetVersion,
    language: language ?? this.language,
    edition: edition.present ? edition.value : this.edition,
    licenseId: licenseId ?? this.licenseId,
    attribution: attribution ?? this.attribution,
    checksum: checksum.present ? checksum.value : this.checksum,
    recordCountsJson: recordCountsJson.present
        ? recordCountsJson.value
        : this.recordCountsJson,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
  );
  Source copyWithCompanion(SourcesCompanion data) {
    return Source(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      datasetVersion: data.datasetVersion.present
          ? data.datasetVersion.value
          : this.datasetVersion,
      language: data.language.present ? data.language.value : this.language,
      edition: data.edition.present ? data.edition.value : this.edition,
      licenseId: data.licenseId.present ? data.licenseId.value : this.licenseId,
      attribution: data.attribution.present
          ? data.attribution.value
          : this.attribution,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      recordCountsJson: data.recordCountsJson.present
          ? data.recordCountsJson.value
          : this.recordCountsJson,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Source(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('datasetVersion: $datasetVersion, ')
          ..write('language: $language, ')
          ..write('edition: $edition, ')
          ..write('licenseId: $licenseId, ')
          ..write('attribution: $attribution, ')
          ..write('checksum: $checksum, ')
          ..write('recordCountsJson: $recordCountsJson, ')
          ..write('verifiedAt: $verifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    url,
    datasetVersion,
    language,
    edition,
    licenseId,
    attribution,
    checksum,
    recordCountsJson,
    verifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Source &&
          other.id == this.id &&
          other.name == this.name &&
          other.url == this.url &&
          other.datasetVersion == this.datasetVersion &&
          other.language == this.language &&
          other.edition == this.edition &&
          other.licenseId == this.licenseId &&
          other.attribution == this.attribution &&
          other.checksum == this.checksum &&
          other.recordCountsJson == this.recordCountsJson &&
          other.verifiedAt == this.verifiedAt);
}

class SourcesCompanion extends UpdateCompanion<Source> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> url;
  final Value<String> datasetVersion;
  final Value<String> language;
  final Value<String?> edition;
  final Value<int> licenseId;
  final Value<String> attribution;
  final Value<String?> checksum;
  final Value<String?> recordCountsJson;
  final Value<DateTime?> verifiedAt;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.datasetVersion = const Value.absent(),
    this.language = const Value.absent(),
    this.edition = const Value.absent(),
    this.licenseId = const Value.absent(),
    this.attribution = const Value.absent(),
    this.checksum = const Value.absent(),
    this.recordCountsJson = const Value.absent(),
    this.verifiedAt = const Value.absent(),
  });
  SourcesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.url = const Value.absent(),
    required String datasetVersion,
    required String language,
    this.edition = const Value.absent(),
    required int licenseId,
    required String attribution,
    this.checksum = const Value.absent(),
    this.recordCountsJson = const Value.absent(),
    this.verifiedAt = const Value.absent(),
  }) : name = Value(name),
       datasetVersion = Value(datasetVersion),
       language = Value(language),
       licenseId = Value(licenseId),
       attribution = Value(attribution);
  static Insertable<Source> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? url,
    Expression<String>? datasetVersion,
    Expression<String>? language,
    Expression<String>? edition,
    Expression<int>? licenseId,
    Expression<String>? attribution,
    Expression<String>? checksum,
    Expression<String>? recordCountsJson,
    Expression<DateTime>? verifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (datasetVersion != null) 'dataset_version': datasetVersion,
      if (language != null) 'language': language,
      if (edition != null) 'edition': edition,
      if (licenseId != null) 'license_id': licenseId,
      if (attribution != null) 'attribution': attribution,
      if (checksum != null) 'checksum': checksum,
      if (recordCountsJson != null) 'record_counts_json': recordCountsJson,
      if (verifiedAt != null) 'verified_at': verifiedAt,
    });
  }

  SourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? url,
    Value<String>? datasetVersion,
    Value<String>? language,
    Value<String?>? edition,
    Value<int>? licenseId,
    Value<String>? attribution,
    Value<String?>? checksum,
    Value<String?>? recordCountsJson,
    Value<DateTime?>? verifiedAt,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      datasetVersion: datasetVersion ?? this.datasetVersion,
      language: language ?? this.language,
      edition: edition ?? this.edition,
      licenseId: licenseId ?? this.licenseId,
      attribution: attribution ?? this.attribution,
      checksum: checksum ?? this.checksum,
      recordCountsJson: recordCountsJson ?? this.recordCountsJson,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (datasetVersion.present) {
      map['dataset_version'] = Variable<String>(datasetVersion.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (licenseId.present) {
      map['license_id'] = Variable<int>(licenseId.value);
    }
    if (attribution.present) {
      map['attribution'] = Variable<String>(attribution.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (recordCountsJson.present) {
      map['record_counts_json'] = Variable<String>(recordCountsJson.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('datasetVersion: $datasetVersion, ')
          ..write('language: $language, ')
          ..write('edition: $edition, ')
          ..write('licenseId: $licenseId, ')
          ..write('attribution: $attribution, ')
          ..write('checksum: $checksum, ')
          ..write('recordCountsJson: $recordCountsJson, ')
          ..write('verifiedAt: $verifiedAt')
          ..write(')'))
        .toString();
  }
}

class $SurahsTable extends Surahs with TableInfo<$SurahsTable, Surah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id)',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameArabicMeta = const VerificationMeta(
    'nameArabic',
  );
  @override
  late final GeneratedColumn<String> nameArabic = GeneratedColumn<String>(
    'name_arabic',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnglishMeta = const VerificationMeta(
    'nameEnglish',
  );
  @override
  late final GeneratedColumn<String> nameEnglish = GeneratedColumn<String>(
    'name_english',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transliterationMeta = const VerificationMeta(
    'transliteration',
  );
  @override
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
    'transliteration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revelationTypeMeta = const VerificationMeta(
    'revelationType',
  );
  @override
  late final GeneratedColumn<String> revelationType = GeneratedColumn<String>(
    'revelation_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ayahCountMeta = const VerificationMeta(
    'ayahCount',
  );
  @override
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
    'ayah_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bismillahTextMeta = const VerificationMeta(
    'bismillahText',
  );
  @override
  late final GeneratedColumn<String> bismillahText = GeneratedColumn<String>(
    'bismillah_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    number,
    nameArabic,
    nameEnglish,
    transliteration,
    revelationType,
    ayahCount,
    bismillahText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Surah> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('name_arabic')) {
      context.handle(
        _nameArabicMeta,
        nameArabic.isAcceptableOrUnknown(data['name_arabic']!, _nameArabicMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArabicMeta);
    }
    if (data.containsKey('name_english')) {
      context.handle(
        _nameEnglishMeta,
        nameEnglish.isAcceptableOrUnknown(
          data['name_english']!,
          _nameEnglishMeta,
        ),
      );
    }
    if (data.containsKey('transliteration')) {
      context.handle(
        _transliterationMeta,
        transliteration.isAcceptableOrUnknown(
          data['transliteration']!,
          _transliterationMeta,
        ),
      );
    }
    if (data.containsKey('revelation_type')) {
      context.handle(
        _revelationTypeMeta,
        revelationType.isAcceptableOrUnknown(
          data['revelation_type']!,
          _revelationTypeMeta,
        ),
      );
    }
    if (data.containsKey('ayah_count')) {
      context.handle(
        _ayahCountMeta,
        ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    if (data.containsKey('bismillah_text')) {
      context.handle(
        _bismillahTextMeta,
        bismillahText.isAcceptableOrUnknown(
          data['bismillah_text']!,
          _bismillahTextMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, number},
  ];
  @override
  Surah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Surah(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      nameArabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_arabic'],
      )!,
      nameEnglish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_english'],
      ),
      transliteration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transliteration'],
      ),
      revelationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revelation_type'],
      ),
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
      bismillahText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bismillah_text'],
      ),
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class Surah extends DataClass implements Insertable<Surah> {
  final int id;
  final int sourceId;
  final int number;
  final String nameArabic;
  final String? nameEnglish;
  final String? transliteration;
  final String? revelationType;
  final int ayahCount;

  /// The surah's bismillah exactly as recorded by the source edition
  /// (null for surahs 1 and 9 in Tanzil; wording/form varies by surah).
  final String? bismillahText;
  const Surah({
    required this.id,
    required this.sourceId,
    required this.number,
    required this.nameArabic,
    this.nameEnglish,
    this.transliteration,
    this.revelationType,
    required this.ayahCount,
    this.bismillahText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<int>(sourceId);
    map['number'] = Variable<int>(number);
    map['name_arabic'] = Variable<String>(nameArabic);
    if (!nullToAbsent || nameEnglish != null) {
      map['name_english'] = Variable<String>(nameEnglish);
    }
    if (!nullToAbsent || transliteration != null) {
      map['transliteration'] = Variable<String>(transliteration);
    }
    if (!nullToAbsent || revelationType != null) {
      map['revelation_type'] = Variable<String>(revelationType);
    }
    map['ayah_count'] = Variable<int>(ayahCount);
    if (!nullToAbsent || bismillahText != null) {
      map['bismillah_text'] = Variable<String>(bismillahText);
    }
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      number: Value(number),
      nameArabic: Value(nameArabic),
      nameEnglish: nameEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEnglish),
      transliteration: transliteration == null && nullToAbsent
          ? const Value.absent()
          : Value(transliteration),
      revelationType: revelationType == null && nullToAbsent
          ? const Value.absent()
          : Value(revelationType),
      ayahCount: Value(ayahCount),
      bismillahText: bismillahText == null && nullToAbsent
          ? const Value.absent()
          : Value(bismillahText),
    );
  }

  factory Surah.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Surah(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      number: serializer.fromJson<int>(json['number']),
      nameArabic: serializer.fromJson<String>(json['nameArabic']),
      nameEnglish: serializer.fromJson<String?>(json['nameEnglish']),
      transliteration: serializer.fromJson<String?>(json['transliteration']),
      revelationType: serializer.fromJson<String?>(json['revelationType']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
      bismillahText: serializer.fromJson<String?>(json['bismillahText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<int>(sourceId),
      'number': serializer.toJson<int>(number),
      'nameArabic': serializer.toJson<String>(nameArabic),
      'nameEnglish': serializer.toJson<String?>(nameEnglish),
      'transliteration': serializer.toJson<String?>(transliteration),
      'revelationType': serializer.toJson<String?>(revelationType),
      'ayahCount': serializer.toJson<int>(ayahCount),
      'bismillahText': serializer.toJson<String?>(bismillahText),
    };
  }

  Surah copyWith({
    int? id,
    int? sourceId,
    int? number,
    String? nameArabic,
    Value<String?> nameEnglish = const Value.absent(),
    Value<String?> transliteration = const Value.absent(),
    Value<String?> revelationType = const Value.absent(),
    int? ayahCount,
    Value<String?> bismillahText = const Value.absent(),
  }) => Surah(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    number: number ?? this.number,
    nameArabic: nameArabic ?? this.nameArabic,
    nameEnglish: nameEnglish.present ? nameEnglish.value : this.nameEnglish,
    transliteration: transliteration.present
        ? transliteration.value
        : this.transliteration,
    revelationType: revelationType.present
        ? revelationType.value
        : this.revelationType,
    ayahCount: ayahCount ?? this.ayahCount,
    bismillahText: bismillahText.present
        ? bismillahText.value
        : this.bismillahText,
  );
  Surah copyWithCompanion(SurahsCompanion data) {
    return Surah(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      number: data.number.present ? data.number.value : this.number,
      nameArabic: data.nameArabic.present
          ? data.nameArabic.value
          : this.nameArabic,
      nameEnglish: data.nameEnglish.present
          ? data.nameEnglish.value
          : this.nameEnglish,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      revelationType: data.revelationType.present
          ? data.revelationType.value
          : this.revelationType,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      bismillahText: data.bismillahText.present
          ? data.bismillahText.value
          : this.bismillahText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Surah(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameEnglish: $nameEnglish, ')
          ..write('transliteration: $transliteration, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('bismillahText: $bismillahText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    number,
    nameArabic,
    nameEnglish,
    transliteration,
    revelationType,
    ayahCount,
    bismillahText,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Surah &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.number == this.number &&
          other.nameArabic == this.nameArabic &&
          other.nameEnglish == this.nameEnglish &&
          other.transliteration == this.transliteration &&
          other.revelationType == this.revelationType &&
          other.ayahCount == this.ayahCount &&
          other.bismillahText == this.bismillahText);
}

class SurahsCompanion extends UpdateCompanion<Surah> {
  final Value<int> id;
  final Value<int> sourceId;
  final Value<int> number;
  final Value<String> nameArabic;
  final Value<String?> nameEnglish;
  final Value<String?> transliteration;
  final Value<String?> revelationType;
  final Value<int> ayahCount;
  final Value<String?> bismillahText;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.number = const Value.absent(),
    this.nameArabic = const Value.absent(),
    this.nameEnglish = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.revelationType = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.bismillahText = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required int sourceId,
    required int number,
    required String nameArabic,
    this.nameEnglish = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.revelationType = const Value.absent(),
    required int ayahCount,
    this.bismillahText = const Value.absent(),
  }) : sourceId = Value(sourceId),
       number = Value(number),
       nameArabic = Value(nameArabic),
       ayahCount = Value(ayahCount);
  static Insertable<Surah> custom({
    Expression<int>? id,
    Expression<int>? sourceId,
    Expression<int>? number,
    Expression<String>? nameArabic,
    Expression<String>? nameEnglish,
    Expression<String>? transliteration,
    Expression<String>? revelationType,
    Expression<int>? ayahCount,
    Expression<String>? bismillahText,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (number != null) 'number': number,
      if (nameArabic != null) 'name_arabic': nameArabic,
      if (nameEnglish != null) 'name_english': nameEnglish,
      if (transliteration != null) 'transliteration': transliteration,
      if (revelationType != null) 'revelation_type': revelationType,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (bismillahText != null) 'bismillah_text': bismillahText,
    });
  }

  SurahsCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceId,
    Value<int>? number,
    Value<String>? nameArabic,
    Value<String?>? nameEnglish,
    Value<String?>? transliteration,
    Value<String?>? revelationType,
    Value<int>? ayahCount,
    Value<String?>? bismillahText,
  }) {
    return SurahsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      number: number ?? this.number,
      nameArabic: nameArabic ?? this.nameArabic,
      nameEnglish: nameEnglish ?? this.nameEnglish,
      transliteration: transliteration ?? this.transliteration,
      revelationType: revelationType ?? this.revelationType,
      ayahCount: ayahCount ?? this.ayahCount,
      bismillahText: bismillahText ?? this.bismillahText,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (nameArabic.present) {
      map['name_arabic'] = Variable<String>(nameArabic.value);
    }
    if (nameEnglish.present) {
      map['name_english'] = Variable<String>(nameEnglish.value);
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (revelationType.present) {
      map['revelation_type'] = Variable<String>(revelationType.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (bismillahText.present) {
      map['bismillah_text'] = Variable<String>(bismillahText.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameEnglish: $nameEnglish, ')
          ..write('transliteration: $transliteration, ')
          ..write('revelationType: $revelationType, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('bismillahText: $bismillahText')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, Ayah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _surahIdMeta = const VerificationMeta(
    'surahId',
  );
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
    'surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES surahs (id)',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id)',
    ),
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arabicTextMeta = const VerificationMeta(
    'arabicText',
  );
  @override
  late final GeneratedColumn<String> arabicText = GeneratedColumn<String>(
    'arabic_text',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _juzNumberMeta = const VerificationMeta(
    'juzNumber',
  );
  @override
  late final GeneratedColumn<int> juzNumber = GeneratedColumn<int>(
    'juz_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hizbNumberMeta = const VerificationMeta(
    'hizbNumber',
  );
  @override
  late final GeneratedColumn<int> hizbNumber = GeneratedColumn<int>(
    'hizb_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datasetVersionMeta = const VerificationMeta(
    'datasetVersion',
  );
  @override
  late final GeneratedColumn<String> datasetVersion = GeneratedColumn<String>(
    'dataset_version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surahId,
    sourceId,
    ayahNumber,
    arabicText,
    juzNumber,
    hizbNumber,
    pageNumber,
    datasetVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ayah> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('arabic_text')) {
      context.handle(
        _arabicTextMeta,
        arabicText.isAcceptableOrUnknown(data['arabic_text']!, _arabicTextMeta),
      );
    } else if (isInserting) {
      context.missing(_arabicTextMeta);
    }
    if (data.containsKey('juz_number')) {
      context.handle(
        _juzNumberMeta,
        juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta),
      );
    }
    if (data.containsKey('hizb_number')) {
      context.handle(
        _hizbNumberMeta,
        hizbNumber.isAcceptableOrUnknown(data['hizb_number']!, _hizbNumberMeta),
      );
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    }
    if (data.containsKey('dataset_version')) {
      context.handle(
        _datasetVersionMeta,
        datasetVersion.isAcceptableOrUnknown(
          data['dataset_version']!,
          _datasetVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_datasetVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, surahId, ayahNumber},
  ];
  @override
  Ayah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ayah(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      arabicText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_text'],
      )!,
      juzNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}juz_number'],
      ),
      hizbNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hizb_number'],
      ),
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      ),
      datasetVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_version'],
      )!,
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class Ayah extends DataClass implements Insertable<Ayah> {
  final int id;
  final int surahId;
  final int sourceId;
  final int ayahNumber;
  final String arabicText;
  final int? juzNumber;
  final int? hizbNumber;

  /// Only set when the source edition defines page numbers exactly.
  final int? pageNumber;
  final String datasetVersion;
  const Ayah({
    required this.id,
    required this.surahId,
    required this.sourceId,
    required this.ayahNumber,
    required this.arabicText,
    this.juzNumber,
    this.hizbNumber,
    this.pageNumber,
    required this.datasetVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['source_id'] = Variable<int>(sourceId);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['arabic_text'] = Variable<String>(arabicText);
    if (!nullToAbsent || juzNumber != null) {
      map['juz_number'] = Variable<int>(juzNumber);
    }
    if (!nullToAbsent || hizbNumber != null) {
      map['hizb_number'] = Variable<int>(hizbNumber);
    }
    if (!nullToAbsent || pageNumber != null) {
      map['page_number'] = Variable<int>(pageNumber);
    }
    map['dataset_version'] = Variable<String>(datasetVersion);
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      sourceId: Value(sourceId),
      ayahNumber: Value(ayahNumber),
      arabicText: Value(arabicText),
      juzNumber: juzNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(juzNumber),
      hizbNumber: hizbNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(hizbNumber),
      pageNumber: pageNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(pageNumber),
      datasetVersion: Value(datasetVersion),
    );
  }

  factory Ayah.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ayah(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      arabicText: serializer.fromJson<String>(json['arabicText']),
      juzNumber: serializer.fromJson<int?>(json['juzNumber']),
      hizbNumber: serializer.fromJson<int?>(json['hizbNumber']),
      pageNumber: serializer.fromJson<int?>(json['pageNumber']),
      datasetVersion: serializer.fromJson<String>(json['datasetVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'sourceId': serializer.toJson<int>(sourceId),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'arabicText': serializer.toJson<String>(arabicText),
      'juzNumber': serializer.toJson<int?>(juzNumber),
      'hizbNumber': serializer.toJson<int?>(hizbNumber),
      'pageNumber': serializer.toJson<int?>(pageNumber),
      'datasetVersion': serializer.toJson<String>(datasetVersion),
    };
  }

  Ayah copyWith({
    int? id,
    int? surahId,
    int? sourceId,
    int? ayahNumber,
    String? arabicText,
    Value<int?> juzNumber = const Value.absent(),
    Value<int?> hizbNumber = const Value.absent(),
    Value<int?> pageNumber = const Value.absent(),
    String? datasetVersion,
  }) => Ayah(
    id: id ?? this.id,
    surahId: surahId ?? this.surahId,
    sourceId: sourceId ?? this.sourceId,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    arabicText: arabicText ?? this.arabicText,
    juzNumber: juzNumber.present ? juzNumber.value : this.juzNumber,
    hizbNumber: hizbNumber.present ? hizbNumber.value : this.hizbNumber,
    pageNumber: pageNumber.present ? pageNumber.value : this.pageNumber,
    datasetVersion: datasetVersion ?? this.datasetVersion,
  );
  Ayah copyWithCompanion(AyahsCompanion data) {
    return Ayah(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      arabicText: data.arabicText.present
          ? data.arabicText.value
          : this.arabicText,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      hizbNumber: data.hizbNumber.present
          ? data.hizbNumber.value
          : this.hizbNumber,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      datasetVersion: data.datasetVersion.present
          ? data.datasetVersion.value
          : this.datasetVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ayah(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('sourceId: $sourceId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('arabicText: $arabicText, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('datasetVersion: $datasetVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surahId,
    sourceId,
    ayahNumber,
    arabicText,
    juzNumber,
    hizbNumber,
    pageNumber,
    datasetVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ayah &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.sourceId == this.sourceId &&
          other.ayahNumber == this.ayahNumber &&
          other.arabicText == this.arabicText &&
          other.juzNumber == this.juzNumber &&
          other.hizbNumber == this.hizbNumber &&
          other.pageNumber == this.pageNumber &&
          other.datasetVersion == this.datasetVersion);
}

class AyahsCompanion extends UpdateCompanion<Ayah> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> sourceId;
  final Value<int> ayahNumber;
  final Value<String> arabicText;
  final Value<int?> juzNumber;
  final Value<int?> hizbNumber;
  final Value<int?> pageNumber;
  final Value<String> datasetVersion;
  const AyahsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.arabicText = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.datasetVersion = const Value.absent(),
  });
  AyahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int sourceId,
    required int ayahNumber,
    required String arabicText,
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    required String datasetVersion,
  }) : surahId = Value(surahId),
       sourceId = Value(sourceId),
       ayahNumber = Value(ayahNumber),
       arabicText = Value(arabicText),
       datasetVersion = Value(datasetVersion);
  static Insertable<Ayah> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? sourceId,
    Expression<int>? ayahNumber,
    Expression<String>? arabicText,
    Expression<int>? juzNumber,
    Expression<int>? hizbNumber,
    Expression<int>? pageNumber,
    Expression<String>? datasetVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (sourceId != null) 'source_id': sourceId,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (arabicText != null) 'arabic_text': arabicText,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (hizbNumber != null) 'hizb_number': hizbNumber,
      if (pageNumber != null) 'page_number': pageNumber,
      if (datasetVersion != null) 'dataset_version': datasetVersion,
    });
  }

  AyahsCompanion copyWith({
    Value<int>? id,
    Value<int>? surahId,
    Value<int>? sourceId,
    Value<int>? ayahNumber,
    Value<String>? arabicText,
    Value<int?>? juzNumber,
    Value<int?>? hizbNumber,
    Value<int?>? pageNumber,
    Value<String>? datasetVersion,
  }) {
    return AyahsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      sourceId: sourceId ?? this.sourceId,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      arabicText: arabicText ?? this.arabicText,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      pageNumber: pageNumber ?? this.pageNumber,
      datasetVersion: datasetVersion ?? this.datasetVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (arabicText.present) {
      map['arabic_text'] = Variable<String>(arabicText.value);
    }
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (hizbNumber.present) {
      map['hizb_number'] = Variable<int>(hizbNumber.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (datasetVersion.present) {
      map['dataset_version'] = Variable<String>(datasetVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('sourceId: $sourceId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('arabicText: $arabicText, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('datasetVersion: $datasetVersion')
          ..write(')'))
        .toString();
  }
}

class $TranslationsTable extends Translations
    with TableInfo<$TranslationsTable, Translation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ayahs (id)',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id)',
    ),
  );
  static const VerificationMeta _licenseIdMeta = const VerificationMeta(
    'licenseId',
  );
  @override
  late final GeneratedColumn<int> licenseId = GeneratedColumn<int>(
    'license_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES licenses (id)',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translatorMeta = const VerificationMeta(
    'translator',
  );
  @override
  late final GeneratedColumn<String> translator = GeneratedColumn<String>(
    'translator',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationTextMeta = const VerificationMeta(
    'translationText',
  );
  @override
  late final GeneratedColumn<String> translationText = GeneratedColumn<String>(
    'translation_text',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  @override
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ayahId,
    sourceId,
    licenseId,
    languageCode,
    translator,
    translationText,
    edition,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Translation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('license_id')) {
      context.handle(
        _licenseIdMeta,
        licenseId.isAcceptableOrUnknown(data['license_id']!, _licenseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_licenseIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('translator')) {
      context.handle(
        _translatorMeta,
        translator.isAcceptableOrUnknown(data['translator']!, _translatorMeta),
      );
    } else if (isInserting) {
      context.missing(_translatorMeta);
    }
    if (data.containsKey('translation_text')) {
      context.handle(
        _translationTextMeta,
        translationText.isAcceptableOrUnknown(
          data['translation_text']!,
          _translationTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationTextMeta);
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ayahId, languageCode, sourceId},
  ];
  @override
  Translation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Translation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      licenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}license_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      translator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translator'],
      )!,
      translationText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_text'],
      )!,
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      ),
    );
  }

  @override
  $TranslationsTable createAlias(String alias) {
    return $TranslationsTable(attachedDatabase, alias);
  }
}

class Translation extends DataClass implements Insertable<Translation> {
  final int id;
  final int ayahId;
  final int sourceId;
  final int licenseId;
  final String languageCode;
  final String translator;
  final String translationText;
  final String? edition;
  const Translation({
    required this.id,
    required this.ayahId,
    required this.sourceId,
    required this.licenseId,
    required this.languageCode,
    required this.translator,
    required this.translationText,
    this.edition,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ayah_id'] = Variable<int>(ayahId);
    map['source_id'] = Variable<int>(sourceId);
    map['license_id'] = Variable<int>(licenseId);
    map['language_code'] = Variable<String>(languageCode);
    map['translator'] = Variable<String>(translator);
    map['translation_text'] = Variable<String>(translationText);
    if (!nullToAbsent || edition != null) {
      map['edition'] = Variable<String>(edition);
    }
    return map;
  }

  TranslationsCompanion toCompanion(bool nullToAbsent) {
    return TranslationsCompanion(
      id: Value(id),
      ayahId: Value(ayahId),
      sourceId: Value(sourceId),
      licenseId: Value(licenseId),
      languageCode: Value(languageCode),
      translator: Value(translator),
      translationText: Value(translationText),
      edition: edition == null && nullToAbsent
          ? const Value.absent()
          : Value(edition),
    );
  }

  factory Translation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Translation(
      id: serializer.fromJson<int>(json['id']),
      ayahId: serializer.fromJson<int>(json['ayahId']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      licenseId: serializer.fromJson<int>(json['licenseId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      translator: serializer.fromJson<String>(json['translator']),
      translationText: serializer.fromJson<String>(json['translationText']),
      edition: serializer.fromJson<String?>(json['edition']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ayahId': serializer.toJson<int>(ayahId),
      'sourceId': serializer.toJson<int>(sourceId),
      'licenseId': serializer.toJson<int>(licenseId),
      'languageCode': serializer.toJson<String>(languageCode),
      'translator': serializer.toJson<String>(translator),
      'translationText': serializer.toJson<String>(translationText),
      'edition': serializer.toJson<String?>(edition),
    };
  }

  Translation copyWith({
    int? id,
    int? ayahId,
    int? sourceId,
    int? licenseId,
    String? languageCode,
    String? translator,
    String? translationText,
    Value<String?> edition = const Value.absent(),
  }) => Translation(
    id: id ?? this.id,
    ayahId: ayahId ?? this.ayahId,
    sourceId: sourceId ?? this.sourceId,
    licenseId: licenseId ?? this.licenseId,
    languageCode: languageCode ?? this.languageCode,
    translator: translator ?? this.translator,
    translationText: translationText ?? this.translationText,
    edition: edition.present ? edition.value : this.edition,
  );
  Translation copyWithCompanion(TranslationsCompanion data) {
    return Translation(
      id: data.id.present ? data.id.value : this.id,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      licenseId: data.licenseId.present ? data.licenseId.value : this.licenseId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      translator: data.translator.present
          ? data.translator.value
          : this.translator,
      translationText: data.translationText.present
          ? data.translationText.value
          : this.translationText,
      edition: data.edition.present ? data.edition.value : this.edition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Translation(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('sourceId: $sourceId, ')
          ..write('licenseId: $licenseId, ')
          ..write('languageCode: $languageCode, ')
          ..write('translator: $translator, ')
          ..write('translationText: $translationText, ')
          ..write('edition: $edition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ayahId,
    sourceId,
    licenseId,
    languageCode,
    translator,
    translationText,
    edition,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Translation &&
          other.id == this.id &&
          other.ayahId == this.ayahId &&
          other.sourceId == this.sourceId &&
          other.licenseId == this.licenseId &&
          other.languageCode == this.languageCode &&
          other.translator == this.translator &&
          other.translationText == this.translationText &&
          other.edition == this.edition);
}

class TranslationsCompanion extends UpdateCompanion<Translation> {
  final Value<int> id;
  final Value<int> ayahId;
  final Value<int> sourceId;
  final Value<int> licenseId;
  final Value<String> languageCode;
  final Value<String> translator;
  final Value<String> translationText;
  final Value<String?> edition;
  const TranslationsCompanion({
    this.id = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.licenseId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.translator = const Value.absent(),
    this.translationText = const Value.absent(),
    this.edition = const Value.absent(),
  });
  TranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int ayahId,
    required int sourceId,
    required int licenseId,
    required String languageCode,
    required String translator,
    required String translationText,
    this.edition = const Value.absent(),
  }) : ayahId = Value(ayahId),
       sourceId = Value(sourceId),
       licenseId = Value(licenseId),
       languageCode = Value(languageCode),
       translator = Value(translator),
       translationText = Value(translationText);
  static Insertable<Translation> custom({
    Expression<int>? id,
    Expression<int>? ayahId,
    Expression<int>? sourceId,
    Expression<int>? licenseId,
    Expression<String>? languageCode,
    Expression<String>? translator,
    Expression<String>? translationText,
    Expression<String>? edition,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ayahId != null) 'ayah_id': ayahId,
      if (sourceId != null) 'source_id': sourceId,
      if (licenseId != null) 'license_id': licenseId,
      if (languageCode != null) 'language_code': languageCode,
      if (translator != null) 'translator': translator,
      if (translationText != null) 'translation_text': translationText,
      if (edition != null) 'edition': edition,
    });
  }

  TranslationsCompanion copyWith({
    Value<int>? id,
    Value<int>? ayahId,
    Value<int>? sourceId,
    Value<int>? licenseId,
    Value<String>? languageCode,
    Value<String>? translator,
    Value<String>? translationText,
    Value<String?>? edition,
  }) {
    return TranslationsCompanion(
      id: id ?? this.id,
      ayahId: ayahId ?? this.ayahId,
      sourceId: sourceId ?? this.sourceId,
      licenseId: licenseId ?? this.licenseId,
      languageCode: languageCode ?? this.languageCode,
      translator: translator ?? this.translator,
      translationText: translationText ?? this.translationText,
      edition: edition ?? this.edition,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (licenseId.present) {
      map['license_id'] = Variable<int>(licenseId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (translator.present) {
      map['translator'] = Variable<String>(translator.value);
    }
    if (translationText.present) {
      map['translation_text'] = Variable<String>(translationText.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationsCompanion(')
          ..write('id: $id, ')
          ..write('ayahId: $ayahId, ')
          ..write('sourceId: $sourceId, ')
          ..write('licenseId: $licenseId, ')
          ..write('languageCode: $languageCode, ')
          ..write('translator: $translator, ')
          ..write('translationText: $translationText, ')
          ..write('edition: $edition')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contentType, contentId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contentType, contentId},
  ];
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;

  /// 'ayah' | 'hadith' | 'position' — validated in the repository layer.
  final String contentType;
  final int contentId;
  final DateTime createdAt;
  const Bookmark({
    required this.id,
    required this.contentType,
    required this.contentId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_type'] = Variable<String>(contentType);
    map['content_id'] = Variable<int>(contentId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      contentType: Value(contentType),
      contentId: Value(contentId),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      contentType: serializer.fromJson<String>(json['contentType']),
      contentId: serializer.fromJson<int>(json['contentId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentType': serializer.toJson<String>(contentType),
      'contentId': serializer.toJson<int>(contentId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith({
    int? id,
    String? contentType,
    int? contentId,
    DateTime? createdAt,
  }) => Bookmark(
    id: id ?? this.id,
    contentType: contentType ?? this.contentType,
    contentId: contentId ?? this.contentId,
    createdAt: createdAt ?? this.createdAt,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('contentType: $contentType, ')
          ..write('contentId: $contentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contentType, contentId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.contentType == this.contentType &&
          other.contentId == this.contentId &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> contentType;
  final Value<int> contentId;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.contentType = const Value.absent(),
    this.contentId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String contentType,
    required int contentId,
    required DateTime createdAt,
  }) : contentType = Value(contentType),
       contentId = Value(contentId),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? contentType,
    Expression<int>? contentId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentType != null) 'content_type': contentType,
      if (contentId != null) 'content_id': contentId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? contentType,
    Value<int>? contentId,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      contentType: contentType ?? this.contentType,
      contentId: contentId ?? this.contentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('contentType: $contentType, ')
          ..write('contentId: $contentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, ReadingProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _surahIdMeta = const VerificationMeta(
    'surahId',
  );
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
    'surah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES surahs (id)',
    ),
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
    'last_read_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explicitlyMarkedReadMeta =
      const VerificationMeta('explicitlyMarkedRead');
  @override
  late final GeneratedColumn<bool> explicitlyMarkedRead = GeneratedColumn<bool>(
    'explicitly_marked_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("explicitly_marked_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surahId,
    ayahNumber,
    lastReadAt,
    explicitlyMarkedRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(
        _surahIdMeta,
        surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastReadAtMeta);
    }
    if (data.containsKey('explicitly_marked_read')) {
      context.handle(
        _explicitlyMarkedReadMeta,
        explicitlyMarkedRead.isAcceptableOrUnknown(
          data['explicitly_marked_read']!,
          _explicitlyMarkedReadMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {surahId, ayahNumber},
  ];
  @override
  ReadingProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_id'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_at'],
      )!,
      explicitlyMarkedRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}explicitly_marked_read'],
      )!,
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }
}

class ReadingProgressData extends DataClass
    implements Insertable<ReadingProgressData> {
  final int id;
  final int surahId;
  final int ayahNumber;
  final DateTime lastReadAt;

  /// True only when the user explicitly marked the ayah as read.
  final bool explicitlyMarkedRead;
  const ReadingProgressData({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.lastReadAt,
    required this.explicitlyMarkedRead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['last_read_at'] = Variable<DateTime>(lastReadAt);
    map['explicitly_marked_read'] = Variable<bool>(explicitlyMarkedRead);
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      id: Value(id),
      surahId: Value(surahId),
      ayahNumber: Value(ayahNumber),
      lastReadAt: Value(lastReadAt),
      explicitlyMarkedRead: Value(explicitlyMarkedRead),
    );
  }

  factory ReadingProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressData(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      lastReadAt: serializer.fromJson<DateTime>(json['lastReadAt']),
      explicitlyMarkedRead: serializer.fromJson<bool>(
        json['explicitlyMarkedRead'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'lastReadAt': serializer.toJson<DateTime>(lastReadAt),
      'explicitlyMarkedRead': serializer.toJson<bool>(explicitlyMarkedRead),
    };
  }

  ReadingProgressData copyWith({
    int? id,
    int? surahId,
    int? ayahNumber,
    DateTime? lastReadAt,
    bool? explicitlyMarkedRead,
  }) => ReadingProgressData(
    id: id ?? this.id,
    surahId: surahId ?? this.surahId,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    lastReadAt: lastReadAt ?? this.lastReadAt,
    explicitlyMarkedRead: explicitlyMarkedRead ?? this.explicitlyMarkedRead,
  );
  ReadingProgressData copyWithCompanion(ReadingProgressCompanion data) {
    return ReadingProgressData(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
      explicitlyMarkedRead: data.explicitlyMarkedRead.present
          ? data.explicitlyMarkedRead.value
          : this.explicitlyMarkedRead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressData(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('explicitlyMarkedRead: $explicitlyMarkedRead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, surahId, ayahNumber, lastReadAt, explicitlyMarkedRead);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressData &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.ayahNumber == this.ayahNumber &&
          other.lastReadAt == this.lastReadAt &&
          other.explicitlyMarkedRead == this.explicitlyMarkedRead);
}

class ReadingProgressCompanion extends UpdateCompanion<ReadingProgressData> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> ayahNumber;
  final Value<DateTime> lastReadAt;
  final Value<bool> explicitlyMarkedRead;
  const ReadingProgressCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.explicitlyMarkedRead = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int ayahNumber,
    required DateTime lastReadAt,
    this.explicitlyMarkedRead = const Value.absent(),
  }) : surahId = Value(surahId),
       ayahNumber = Value(ayahNumber),
       lastReadAt = Value(lastReadAt);
  static Insertable<ReadingProgressData> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? ayahNumber,
    Expression<DateTime>? lastReadAt,
    Expression<bool>? explicitlyMarkedRead,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (explicitlyMarkedRead != null)
        'explicitly_marked_read': explicitlyMarkedRead,
    });
  }

  ReadingProgressCompanion copyWith({
    Value<int>? id,
    Value<int>? surahId,
    Value<int>? ayahNumber,
    Value<DateTime>? lastReadAt,
    Value<bool>? explicitlyMarkedRead,
  }) {
    return ReadingProgressCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      explicitlyMarkedRead: explicitlyMarkedRead ?? this.explicitlyMarkedRead,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (explicitlyMarkedRead.present) {
      map['explicitly_marked_read'] = Variable<bool>(
        explicitlyMarkedRead.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('explicitlyMarkedRead: $explicitlyMarkedRead')
          ..write(')'))
        .toString();
  }
}

class $PersonalNotesTable extends PersonalNotes
    with TableInfo<$PersonalNotesTable, PersonalNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    contentType,
    contentId,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contentType, contentId},
  ];
  @override
  PersonalNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PersonalNotesTable createAlias(String alias) {
    return $PersonalNotesTable(attachedDatabase, alias);
  }
}

class PersonalNote extends DataClass implements Insertable<PersonalNote> {
  final int id;
  final String contentType;
  final int contentId;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PersonalNote({
    required this.id,
    required this.contentType,
    required this.contentId,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_type'] = Variable<String>(contentType);
    map['content_id'] = Variable<int>(contentId);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PersonalNotesCompanion toCompanion(bool nullToAbsent) {
    return PersonalNotesCompanion(
      id: Value(id),
      contentType: Value(contentType),
      contentId: Value(contentId),
      note: Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PersonalNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalNote(
      id: serializer.fromJson<int>(json['id']),
      contentType: serializer.fromJson<String>(json['contentType']),
      contentId: serializer.fromJson<int>(json['contentId']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentType': serializer.toJson<String>(contentType),
      'contentId': serializer.toJson<int>(contentId),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PersonalNote copyWith({
    int? id,
    String? contentType,
    int? contentId,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PersonalNote(
    id: id ?? this.id,
    contentType: contentType ?? this.contentType,
    contentId: contentId ?? this.contentId,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PersonalNote copyWithCompanion(PersonalNotesCompanion data) {
    return PersonalNote(
      id: data.id.present ? data.id.value : this.id,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalNote(')
          ..write('id: $id, ')
          ..write('contentType: $contentType, ')
          ..write('contentId: $contentId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, contentType, contentId, note, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalNote &&
          other.id == this.id &&
          other.contentType == this.contentType &&
          other.contentId == this.contentId &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PersonalNotesCompanion extends UpdateCompanion<PersonalNote> {
  final Value<int> id;
  final Value<String> contentType;
  final Value<int> contentId;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PersonalNotesCompanion({
    this.id = const Value.absent(),
    this.contentType = const Value.absent(),
    this.contentId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PersonalNotesCompanion.insert({
    this.id = const Value.absent(),
    required String contentType,
    required int contentId,
    required String note,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : contentType = Value(contentType),
       contentId = Value(contentId),
       note = Value(note),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PersonalNote> custom({
    Expression<int>? id,
    Expression<String>? contentType,
    Expression<int>? contentId,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentType != null) 'content_type': contentType,
      if (contentId != null) 'content_id': contentId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PersonalNotesCompanion copyWith({
    Value<int>? id,
    Value<String>? contentType,
    Value<int>? contentId,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PersonalNotesCompanion(
      id: id ?? this.id,
      contentType: contentType ?? this.contentType,
      contentId: contentId ?? this.contentId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalNotesCompanion(')
          ..write('id: $id, ')
          ..write('contentType: $contentType, ')
          ..write('contentId: $contentId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionsTable extends ReadingSessions
    with TableInfo<$ReadingSessionsTable, ReadingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startPositionMeta = const VerificationMeta(
    'startPosition',
  );
  @override
  late final GeneratedColumn<String> startPosition = GeneratedColumn<String>(
    'start_position',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endPositionMeta = const VerificationMeta(
    'endPosition',
  );
  @override
  late final GeneratedColumn<String> endPosition = GeneratedColumn<String>(
    'end_position',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startPosition,
    endPosition,
    startedAt,
    endedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_position')) {
      context.handle(
        _startPositionMeta,
        startPosition.isAcceptableOrUnknown(
          data['start_position']!,
          _startPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startPositionMeta);
    }
    if (data.containsKey('end_position')) {
      context.handle(
        _endPositionMeta,
        endPosition.isAcceptableOrUnknown(
          data['end_position']!,
          _endPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endPositionMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_position'],
      )!,
      endPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_position'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $ReadingSessionsTable createAlias(String alias) {
    return $ReadingSessionsTable(attachedDatabase, alias);
  }
}

class ReadingSession extends DataClass implements Insertable<ReadingSession> {
  final int id;
  final String startPosition;
  final String endPosition;
  final DateTime startedAt;
  final DateTime? endedAt;
  const ReadingSession({
    required this.id,
    required this.startPosition,
    required this.endPosition,
    required this.startedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_position'] = Variable<String>(startPosition);
    map['end_position'] = Variable<String>(endPosition);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  ReadingSessionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingSessionsCompanion(
      id: Value(id),
      startPosition: Value(startPosition),
      endPosition: Value(endPosition),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
    );
  }

  factory ReadingSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSession(
      id: serializer.fromJson<int>(json['id']),
      startPosition: serializer.fromJson<String>(json['startPosition']),
      endPosition: serializer.fromJson<String>(json['endPosition']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startPosition': serializer.toJson<String>(startPosition),
      'endPosition': serializer.toJson<String>(endPosition),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  ReadingSession copyWith({
    int? id,
    String? startPosition,
    String? endPosition,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => ReadingSession(
    id: id ?? this.id,
    startPosition: startPosition ?? this.startPosition,
    endPosition: endPosition ?? this.endPosition,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  ReadingSession copyWithCompanion(ReadingSessionsCompanion data) {
    return ReadingSession(
      id: data.id.present ? data.id.value : this.id,
      startPosition: data.startPosition.present
          ? data.startPosition.value
          : this.startPosition,
      endPosition: data.endPosition.present
          ? data.endPosition.value
          : this.endPosition,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSession(')
          ..write('id: $id, ')
          ..write('startPosition: $startPosition, ')
          ..write('endPosition: $endPosition, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startPosition, endPosition, startedAt, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSession &&
          other.id == this.id &&
          other.startPosition == this.startPosition &&
          other.endPosition == this.endPosition &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt);
}

class ReadingSessionsCompanion extends UpdateCompanion<ReadingSession> {
  final Value<int> id;
  final Value<String> startPosition;
  final Value<String> endPosition;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  const ReadingSessionsCompanion({
    this.id = const Value.absent(),
    this.startPosition = const Value.absent(),
    this.endPosition = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
  });
  ReadingSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String startPosition,
    required String endPosition,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
  }) : startPosition = Value(startPosition),
       endPosition = Value(endPosition),
       startedAt = Value(startedAt);
  static Insertable<ReadingSession> custom({
    Expression<int>? id,
    Expression<String>? startPosition,
    Expression<String>? endPosition,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startPosition != null) 'start_position': startPosition,
      if (endPosition != null) 'end_position': endPosition,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
    });
  }

  ReadingSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? startPosition,
    Value<String>? endPosition,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
  }) {
    return ReadingSessionsCompanion(
      id: id ?? this.id,
      startPosition: startPosition ?? this.startPosition,
      endPosition: endPosition ?? this.endPosition,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startPosition.present) {
      map['start_position'] = Variable<String>(startPosition.value);
    }
    if (endPosition.present) {
      map['end_position'] = Variable<String>(endPosition.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('startPosition: $startPosition, ')
          ..write('endPosition: $endPosition, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsEntriesTable extends AppSettingsEntries
    with TableInfo<$AppSettingsEntriesTable, AppSettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _settingsKeyMeta = const VerificationMeta(
    'settingsKey',
  );
  @override
  late final GeneratedColumn<String> settingsKey = GeneratedColumn<String>(
    'settings_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, settingsKey, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('settings_key')) {
      context.handle(
        _settingsKeyMeta,
        settingsKey.isAcceptableOrUnknown(
          data['settings_key']!,
          _settingsKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsKeyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {settingsKey},
  ];
  @override
  AppSettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      settingsKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsEntriesTable createAlias(String alias) {
    return $AppSettingsEntriesTable(attachedDatabase, alias);
  }
}

class AppSettingsEntry extends DataClass
    implements Insertable<AppSettingsEntry> {
  final int id;
  final String settingsKey;
  final String value;
  const AppSettingsEntry({
    required this.id,
    required this.settingsKey,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['settings_key'] = Variable<String>(settingsKey);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsEntriesCompanion(
      id: Value(id),
      settingsKey: Value(settingsKey),
      value: Value(value),
    );
  }

  factory AppSettingsEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsEntry(
      id: serializer.fromJson<int>(json['id']),
      settingsKey: serializer.fromJson<String>(json['settingsKey']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'settingsKey': serializer.toJson<String>(settingsKey),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingsEntry copyWith({int? id, String? settingsKey, String? value}) =>
      AppSettingsEntry(
        id: id ?? this.id,
        settingsKey: settingsKey ?? this.settingsKey,
        value: value ?? this.value,
      );
  AppSettingsEntry copyWithCompanion(AppSettingsEntriesCompanion data) {
    return AppSettingsEntry(
      id: data.id.present ? data.id.value : this.id,
      settingsKey: data.settingsKey.present
          ? data.settingsKey.value
          : this.settingsKey,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntry(')
          ..write('id: $id, ')
          ..write('settingsKey: $settingsKey, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, settingsKey, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsEntry &&
          other.id == this.id &&
          other.settingsKey == this.settingsKey &&
          other.value == this.value);
}

class AppSettingsEntriesCompanion extends UpdateCompanion<AppSettingsEntry> {
  final Value<int> id;
  final Value<String> settingsKey;
  final Value<String> value;
  const AppSettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.settingsKey = const Value.absent(),
    this.value = const Value.absent(),
  });
  AppSettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String settingsKey,
    required String value,
  }) : settingsKey = Value(settingsKey),
       value = Value(value);
  static Insertable<AppSettingsEntry> custom({
    Expression<int>? id,
    Expression<String>? settingsKey,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (settingsKey != null) 'settings_key': settingsKey,
      if (value != null) 'value': value,
    });
  }

  AppSettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? settingsKey,
    Value<String>? value,
  }) {
    return AppSettingsEntriesCompanion(
      id: id ?? this.id,
      settingsKey: settingsKey ?? this.settingsKey,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (settingsKey.present) {
      map['settings_key'] = Variable<String>(settingsKey.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('settingsKey: $settingsKey, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $HadeethEncEntriesTable extends HadeethEncEntries
    with TableInfo<$HadeethEncEntriesTable, HadeethEncEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HadeethEncEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _hadeethEncIdMeta = const VerificationMeta(
    'hadeethEncId',
  );
  @override
  late final GeneratedColumn<int> hadeethEncId = GeneratedColumn<int>(
    'hadeeth_enc_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEnMeta = const VerificationMeta(
    'titleEn',
  );
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
    'title_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleUrMeta = const VerificationMeta(
    'titleUr',
  );
  @override
  late final GeneratedColumn<String> titleUr = GeneratedColumn<String>(
    'title_ur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matnArMeta = const VerificationMeta('matnAr');
  @override
  late final GeneratedColumn<String> matnAr = GeneratedColumn<String>(
    'matn_ar',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matnEnMeta = const VerificationMeta('matnEn');
  @override
  late final GeneratedColumn<String> matnEn = GeneratedColumn<String>(
    'matn_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matnUrMeta = const VerificationMeta('matnUr');
  @override
  late final GeneratedColumn<String> matnUr = GeneratedColumn<String>(
    'matn_ur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _explanationArMeta = const VerificationMeta(
    'explanationAr',
  );
  @override
  late final GeneratedColumn<String> explanationAr = GeneratedColumn<String>(
    'explanation_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _explanationEnMeta = const VerificationMeta(
    'explanationEn',
  );
  @override
  late final GeneratedColumn<String> explanationEn = GeneratedColumn<String>(
    'explanation_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _explanationUrMeta = const VerificationMeta(
    'explanationUr',
  );
  @override
  late final GeneratedColumn<String> explanationUr = GeneratedColumn<String>(
    'explanation_ur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _benefitsArMeta = const VerificationMeta(
    'benefitsAr',
  );
  @override
  late final GeneratedColumn<String> benefitsAr = GeneratedColumn<String>(
    'benefits_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _benefitsEnMeta = const VerificationMeta(
    'benefitsEn',
  );
  @override
  late final GeneratedColumn<String> benefitsEn = GeneratedColumn<String>(
    'benefits_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _benefitsUrMeta = const VerificationMeta(
    'benefitsUr',
  );
  @override
  late final GeneratedColumn<String> benefitsUr = GeneratedColumn<String>(
    'benefits_ur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeArMeta = const VerificationMeta(
    'gradeAr',
  );
  @override
  late final GeneratedColumn<String> gradeAr = GeneratedColumn<String>(
    'grade_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeEnMeta = const VerificationMeta(
    'gradeEn',
  );
  @override
  late final GeneratedColumn<String> gradeEn = GeneratedColumn<String>(
    'grade_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeUrMeta = const VerificationMeta(
    'gradeUr',
  );
  @override
  late final GeneratedColumn<String> gradeUr = GeneratedColumn<String>(
    'grade_ur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takhrijArMeta = const VerificationMeta(
    'takhrijAr',
  );
  @override
  late final GeneratedColumn<String> takhrijAr = GeneratedColumn<String>(
    'takhrij_ar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takhrijEnMeta = const VerificationMeta(
    'takhrijEn',
  );
  @override
  late final GeneratedColumn<String> takhrijEn = GeneratedColumn<String>(
    'takhrij_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takhrijUrMeta = const VerificationMeta(
    'takhrijUr',
  );
  @override
  late final GeneratedColumn<String> takhrijUr = GeneratedColumn<String>(
    'takhrij_ur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    hadeethEncId,
    titleAr,
    titleEn,
    titleUr,
    matnAr,
    matnEn,
    matnUr,
    explanationAr,
    explanationEn,
    explanationUr,
    benefitsAr,
    benefitsEn,
    benefitsUr,
    gradeAr,
    gradeEn,
    gradeUr,
    takhrijAr,
    takhrijEn,
    takhrijUr,
    link,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadeeth_enc_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadeethEncEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('hadeeth_enc_id')) {
      context.handle(
        _hadeethEncIdMeta,
        hadeethEncId.isAcceptableOrUnknown(
          data['hadeeth_enc_id']!,
          _hadeethEncIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hadeethEncIdMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    } else if (isInserting) {
      context.missing(_titleArMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(
        _titleEnMeta,
        titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta),
      );
    }
    if (data.containsKey('title_ur')) {
      context.handle(
        _titleUrMeta,
        titleUr.isAcceptableOrUnknown(data['title_ur']!, _titleUrMeta),
      );
    }
    if (data.containsKey('matn_ar')) {
      context.handle(
        _matnArMeta,
        matnAr.isAcceptableOrUnknown(data['matn_ar']!, _matnArMeta),
      );
    } else if (isInserting) {
      context.missing(_matnArMeta);
    }
    if (data.containsKey('matn_en')) {
      context.handle(
        _matnEnMeta,
        matnEn.isAcceptableOrUnknown(data['matn_en']!, _matnEnMeta),
      );
    }
    if (data.containsKey('matn_ur')) {
      context.handle(
        _matnUrMeta,
        matnUr.isAcceptableOrUnknown(data['matn_ur']!, _matnUrMeta),
      );
    }
    if (data.containsKey('explanation_ar')) {
      context.handle(
        _explanationArMeta,
        explanationAr.isAcceptableOrUnknown(
          data['explanation_ar']!,
          _explanationArMeta,
        ),
      );
    }
    if (data.containsKey('explanation_en')) {
      context.handle(
        _explanationEnMeta,
        explanationEn.isAcceptableOrUnknown(
          data['explanation_en']!,
          _explanationEnMeta,
        ),
      );
    }
    if (data.containsKey('explanation_ur')) {
      context.handle(
        _explanationUrMeta,
        explanationUr.isAcceptableOrUnknown(
          data['explanation_ur']!,
          _explanationUrMeta,
        ),
      );
    }
    if (data.containsKey('benefits_ar')) {
      context.handle(
        _benefitsArMeta,
        benefitsAr.isAcceptableOrUnknown(data['benefits_ar']!, _benefitsArMeta),
      );
    }
    if (data.containsKey('benefits_en')) {
      context.handle(
        _benefitsEnMeta,
        benefitsEn.isAcceptableOrUnknown(data['benefits_en']!, _benefitsEnMeta),
      );
    }
    if (data.containsKey('benefits_ur')) {
      context.handle(
        _benefitsUrMeta,
        benefitsUr.isAcceptableOrUnknown(data['benefits_ur']!, _benefitsUrMeta),
      );
    }
    if (data.containsKey('grade_ar')) {
      context.handle(
        _gradeArMeta,
        gradeAr.isAcceptableOrUnknown(data['grade_ar']!, _gradeArMeta),
      );
    }
    if (data.containsKey('grade_en')) {
      context.handle(
        _gradeEnMeta,
        gradeEn.isAcceptableOrUnknown(data['grade_en']!, _gradeEnMeta),
      );
    }
    if (data.containsKey('grade_ur')) {
      context.handle(
        _gradeUrMeta,
        gradeUr.isAcceptableOrUnknown(data['grade_ur']!, _gradeUrMeta),
      );
    }
    if (data.containsKey('takhrij_ar')) {
      context.handle(
        _takhrijArMeta,
        takhrijAr.isAcceptableOrUnknown(data['takhrij_ar']!, _takhrijArMeta),
      );
    }
    if (data.containsKey('takhrij_en')) {
      context.handle(
        _takhrijEnMeta,
        takhrijEn.isAcceptableOrUnknown(data['takhrij_en']!, _takhrijEnMeta),
      );
    }
    if (data.containsKey('takhrij_ur')) {
      context.handle(
        _takhrijUrMeta,
        takhrijUr.isAcceptableOrUnknown(data['takhrij_ur']!, _takhrijUrMeta),
      );
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {hadeethEncId},
  ];
  @override
  HadeethEncEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadeethEncEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      hadeethEncId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadeeth_enc_id'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      )!,
      titleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_en'],
      ),
      titleUr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ur'],
      ),
      matnAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matn_ar'],
      )!,
      matnEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matn_en'],
      ),
      matnUr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matn_ur'],
      ),
      explanationAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_ar'],
      ),
      explanationEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_en'],
      ),
      explanationUr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_ur'],
      ),
      benefitsAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}benefits_ar'],
      ),
      benefitsEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}benefits_en'],
      ),
      benefitsUr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}benefits_ur'],
      ),
      gradeAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_ar'],
      ),
      gradeEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_en'],
      ),
      gradeUr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_ur'],
      ),
      takhrijAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}takhrij_ar'],
      ),
      takhrijEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}takhrij_en'],
      ),
      takhrijUr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}takhrij_ur'],
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
    );
  }

  @override
  $HadeethEncEntriesTable createAlias(String alias) {
    return $HadeethEncEntriesTable(attachedDatabase, alias);
  }
}

class HadeethEncEntry extends DataClass implements Insertable<HadeethEncEntry> {
  final int id;

  /// The source's own numeric id (from its browse URL).
  final int hadeethEncId;
  final String titleAr;
  final String? titleEn;
  final String? titleUr;
  final String matnAr;
  final String? matnEn;
  final String? matnUr;
  final String? explanationAr;
  final String? explanationEn;
  final String? explanationUr;
  final String? benefitsAr;
  final String? benefitsEn;
  final String? benefitsUr;
  final String? gradeAr;
  final String? gradeEn;
  final String? gradeUr;
  final String? takhrijAr;
  final String? takhrijEn;
  final String? takhrijUr;
  final String? link;
  const HadeethEncEntry({
    required this.id,
    required this.hadeethEncId,
    required this.titleAr,
    this.titleEn,
    this.titleUr,
    required this.matnAr,
    this.matnEn,
    this.matnUr,
    this.explanationAr,
    this.explanationEn,
    this.explanationUr,
    this.benefitsAr,
    this.benefitsEn,
    this.benefitsUr,
    this.gradeAr,
    this.gradeEn,
    this.gradeUr,
    this.takhrijAr,
    this.takhrijEn,
    this.takhrijUr,
    this.link,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['hadeeth_enc_id'] = Variable<int>(hadeethEncId);
    map['title_ar'] = Variable<String>(titleAr);
    if (!nullToAbsent || titleEn != null) {
      map['title_en'] = Variable<String>(titleEn);
    }
    if (!nullToAbsent || titleUr != null) {
      map['title_ur'] = Variable<String>(titleUr);
    }
    map['matn_ar'] = Variable<String>(matnAr);
    if (!nullToAbsent || matnEn != null) {
      map['matn_en'] = Variable<String>(matnEn);
    }
    if (!nullToAbsent || matnUr != null) {
      map['matn_ur'] = Variable<String>(matnUr);
    }
    if (!nullToAbsent || explanationAr != null) {
      map['explanation_ar'] = Variable<String>(explanationAr);
    }
    if (!nullToAbsent || explanationEn != null) {
      map['explanation_en'] = Variable<String>(explanationEn);
    }
    if (!nullToAbsent || explanationUr != null) {
      map['explanation_ur'] = Variable<String>(explanationUr);
    }
    if (!nullToAbsent || benefitsAr != null) {
      map['benefits_ar'] = Variable<String>(benefitsAr);
    }
    if (!nullToAbsent || benefitsEn != null) {
      map['benefits_en'] = Variable<String>(benefitsEn);
    }
    if (!nullToAbsent || benefitsUr != null) {
      map['benefits_ur'] = Variable<String>(benefitsUr);
    }
    if (!nullToAbsent || gradeAr != null) {
      map['grade_ar'] = Variable<String>(gradeAr);
    }
    if (!nullToAbsent || gradeEn != null) {
      map['grade_en'] = Variable<String>(gradeEn);
    }
    if (!nullToAbsent || gradeUr != null) {
      map['grade_ur'] = Variable<String>(gradeUr);
    }
    if (!nullToAbsent || takhrijAr != null) {
      map['takhrij_ar'] = Variable<String>(takhrijAr);
    }
    if (!nullToAbsent || takhrijEn != null) {
      map['takhrij_en'] = Variable<String>(takhrijEn);
    }
    if (!nullToAbsent || takhrijUr != null) {
      map['takhrij_ur'] = Variable<String>(takhrijUr);
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    return map;
  }

  HadeethEncEntriesCompanion toCompanion(bool nullToAbsent) {
    return HadeethEncEntriesCompanion(
      id: Value(id),
      hadeethEncId: Value(hadeethEncId),
      titleAr: Value(titleAr),
      titleEn: titleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(titleEn),
      titleUr: titleUr == null && nullToAbsent
          ? const Value.absent()
          : Value(titleUr),
      matnAr: Value(matnAr),
      matnEn: matnEn == null && nullToAbsent
          ? const Value.absent()
          : Value(matnEn),
      matnUr: matnUr == null && nullToAbsent
          ? const Value.absent()
          : Value(matnUr),
      explanationAr: explanationAr == null && nullToAbsent
          ? const Value.absent()
          : Value(explanationAr),
      explanationEn: explanationEn == null && nullToAbsent
          ? const Value.absent()
          : Value(explanationEn),
      explanationUr: explanationUr == null && nullToAbsent
          ? const Value.absent()
          : Value(explanationUr),
      benefitsAr: benefitsAr == null && nullToAbsent
          ? const Value.absent()
          : Value(benefitsAr),
      benefitsEn: benefitsEn == null && nullToAbsent
          ? const Value.absent()
          : Value(benefitsEn),
      benefitsUr: benefitsUr == null && nullToAbsent
          ? const Value.absent()
          : Value(benefitsUr),
      gradeAr: gradeAr == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeAr),
      gradeEn: gradeEn == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeEn),
      gradeUr: gradeUr == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeUr),
      takhrijAr: takhrijAr == null && nullToAbsent
          ? const Value.absent()
          : Value(takhrijAr),
      takhrijEn: takhrijEn == null && nullToAbsent
          ? const Value.absent()
          : Value(takhrijEn),
      takhrijUr: takhrijUr == null && nullToAbsent
          ? const Value.absent()
          : Value(takhrijUr),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
    );
  }

  factory HadeethEncEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadeethEncEntry(
      id: serializer.fromJson<int>(json['id']),
      hadeethEncId: serializer.fromJson<int>(json['hadeethEncId']),
      titleAr: serializer.fromJson<String>(json['titleAr']),
      titleEn: serializer.fromJson<String?>(json['titleEn']),
      titleUr: serializer.fromJson<String?>(json['titleUr']),
      matnAr: serializer.fromJson<String>(json['matnAr']),
      matnEn: serializer.fromJson<String?>(json['matnEn']),
      matnUr: serializer.fromJson<String?>(json['matnUr']),
      explanationAr: serializer.fromJson<String?>(json['explanationAr']),
      explanationEn: serializer.fromJson<String?>(json['explanationEn']),
      explanationUr: serializer.fromJson<String?>(json['explanationUr']),
      benefitsAr: serializer.fromJson<String?>(json['benefitsAr']),
      benefitsEn: serializer.fromJson<String?>(json['benefitsEn']),
      benefitsUr: serializer.fromJson<String?>(json['benefitsUr']),
      gradeAr: serializer.fromJson<String?>(json['gradeAr']),
      gradeEn: serializer.fromJson<String?>(json['gradeEn']),
      gradeUr: serializer.fromJson<String?>(json['gradeUr']),
      takhrijAr: serializer.fromJson<String?>(json['takhrijAr']),
      takhrijEn: serializer.fromJson<String?>(json['takhrijEn']),
      takhrijUr: serializer.fromJson<String?>(json['takhrijUr']),
      link: serializer.fromJson<String?>(json['link']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'hadeethEncId': serializer.toJson<int>(hadeethEncId),
      'titleAr': serializer.toJson<String>(titleAr),
      'titleEn': serializer.toJson<String?>(titleEn),
      'titleUr': serializer.toJson<String?>(titleUr),
      'matnAr': serializer.toJson<String>(matnAr),
      'matnEn': serializer.toJson<String?>(matnEn),
      'matnUr': serializer.toJson<String?>(matnUr),
      'explanationAr': serializer.toJson<String?>(explanationAr),
      'explanationEn': serializer.toJson<String?>(explanationEn),
      'explanationUr': serializer.toJson<String?>(explanationUr),
      'benefitsAr': serializer.toJson<String?>(benefitsAr),
      'benefitsEn': serializer.toJson<String?>(benefitsEn),
      'benefitsUr': serializer.toJson<String?>(benefitsUr),
      'gradeAr': serializer.toJson<String?>(gradeAr),
      'gradeEn': serializer.toJson<String?>(gradeEn),
      'gradeUr': serializer.toJson<String?>(gradeUr),
      'takhrijAr': serializer.toJson<String?>(takhrijAr),
      'takhrijEn': serializer.toJson<String?>(takhrijEn),
      'takhrijUr': serializer.toJson<String?>(takhrijUr),
      'link': serializer.toJson<String?>(link),
    };
  }

  HadeethEncEntry copyWith({
    int? id,
    int? hadeethEncId,
    String? titleAr,
    Value<String?> titleEn = const Value.absent(),
    Value<String?> titleUr = const Value.absent(),
    String? matnAr,
    Value<String?> matnEn = const Value.absent(),
    Value<String?> matnUr = const Value.absent(),
    Value<String?> explanationAr = const Value.absent(),
    Value<String?> explanationEn = const Value.absent(),
    Value<String?> explanationUr = const Value.absent(),
    Value<String?> benefitsAr = const Value.absent(),
    Value<String?> benefitsEn = const Value.absent(),
    Value<String?> benefitsUr = const Value.absent(),
    Value<String?> gradeAr = const Value.absent(),
    Value<String?> gradeEn = const Value.absent(),
    Value<String?> gradeUr = const Value.absent(),
    Value<String?> takhrijAr = const Value.absent(),
    Value<String?> takhrijEn = const Value.absent(),
    Value<String?> takhrijUr = const Value.absent(),
    Value<String?> link = const Value.absent(),
  }) => HadeethEncEntry(
    id: id ?? this.id,
    hadeethEncId: hadeethEncId ?? this.hadeethEncId,
    titleAr: titleAr ?? this.titleAr,
    titleEn: titleEn.present ? titleEn.value : this.titleEn,
    titleUr: titleUr.present ? titleUr.value : this.titleUr,
    matnAr: matnAr ?? this.matnAr,
    matnEn: matnEn.present ? matnEn.value : this.matnEn,
    matnUr: matnUr.present ? matnUr.value : this.matnUr,
    explanationAr: explanationAr.present
        ? explanationAr.value
        : this.explanationAr,
    explanationEn: explanationEn.present
        ? explanationEn.value
        : this.explanationEn,
    explanationUr: explanationUr.present
        ? explanationUr.value
        : this.explanationUr,
    benefitsAr: benefitsAr.present ? benefitsAr.value : this.benefitsAr,
    benefitsEn: benefitsEn.present ? benefitsEn.value : this.benefitsEn,
    benefitsUr: benefitsUr.present ? benefitsUr.value : this.benefitsUr,
    gradeAr: gradeAr.present ? gradeAr.value : this.gradeAr,
    gradeEn: gradeEn.present ? gradeEn.value : this.gradeEn,
    gradeUr: gradeUr.present ? gradeUr.value : this.gradeUr,
    takhrijAr: takhrijAr.present ? takhrijAr.value : this.takhrijAr,
    takhrijEn: takhrijEn.present ? takhrijEn.value : this.takhrijEn,
    takhrijUr: takhrijUr.present ? takhrijUr.value : this.takhrijUr,
    link: link.present ? link.value : this.link,
  );
  HadeethEncEntry copyWithCompanion(HadeethEncEntriesCompanion data) {
    return HadeethEncEntry(
      id: data.id.present ? data.id.value : this.id,
      hadeethEncId: data.hadeethEncId.present
          ? data.hadeethEncId.value
          : this.hadeethEncId,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      titleEn: data.titleEn.present ? data.titleEn.value : this.titleEn,
      titleUr: data.titleUr.present ? data.titleUr.value : this.titleUr,
      matnAr: data.matnAr.present ? data.matnAr.value : this.matnAr,
      matnEn: data.matnEn.present ? data.matnEn.value : this.matnEn,
      matnUr: data.matnUr.present ? data.matnUr.value : this.matnUr,
      explanationAr: data.explanationAr.present
          ? data.explanationAr.value
          : this.explanationAr,
      explanationEn: data.explanationEn.present
          ? data.explanationEn.value
          : this.explanationEn,
      explanationUr: data.explanationUr.present
          ? data.explanationUr.value
          : this.explanationUr,
      benefitsAr: data.benefitsAr.present
          ? data.benefitsAr.value
          : this.benefitsAr,
      benefitsEn: data.benefitsEn.present
          ? data.benefitsEn.value
          : this.benefitsEn,
      benefitsUr: data.benefitsUr.present
          ? data.benefitsUr.value
          : this.benefitsUr,
      gradeAr: data.gradeAr.present ? data.gradeAr.value : this.gradeAr,
      gradeEn: data.gradeEn.present ? data.gradeEn.value : this.gradeEn,
      gradeUr: data.gradeUr.present ? data.gradeUr.value : this.gradeUr,
      takhrijAr: data.takhrijAr.present ? data.takhrijAr.value : this.takhrijAr,
      takhrijEn: data.takhrijEn.present ? data.takhrijEn.value : this.takhrijEn,
      takhrijUr: data.takhrijUr.present ? data.takhrijUr.value : this.takhrijUr,
      link: data.link.present ? data.link.value : this.link,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadeethEncEntry(')
          ..write('id: $id, ')
          ..write('hadeethEncId: $hadeethEncId, ')
          ..write('titleAr: $titleAr, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleUr: $titleUr, ')
          ..write('matnAr: $matnAr, ')
          ..write('matnEn: $matnEn, ')
          ..write('matnUr: $matnUr, ')
          ..write('explanationAr: $explanationAr, ')
          ..write('explanationEn: $explanationEn, ')
          ..write('explanationUr: $explanationUr, ')
          ..write('benefitsAr: $benefitsAr, ')
          ..write('benefitsEn: $benefitsEn, ')
          ..write('benefitsUr: $benefitsUr, ')
          ..write('gradeAr: $gradeAr, ')
          ..write('gradeEn: $gradeEn, ')
          ..write('gradeUr: $gradeUr, ')
          ..write('takhrijAr: $takhrijAr, ')
          ..write('takhrijEn: $takhrijEn, ')
          ..write('takhrijUr: $takhrijUr, ')
          ..write('link: $link')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    hadeethEncId,
    titleAr,
    titleEn,
    titleUr,
    matnAr,
    matnEn,
    matnUr,
    explanationAr,
    explanationEn,
    explanationUr,
    benefitsAr,
    benefitsEn,
    benefitsUr,
    gradeAr,
    gradeEn,
    gradeUr,
    takhrijAr,
    takhrijEn,
    takhrijUr,
    link,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadeethEncEntry &&
          other.id == this.id &&
          other.hadeethEncId == this.hadeethEncId &&
          other.titleAr == this.titleAr &&
          other.titleEn == this.titleEn &&
          other.titleUr == this.titleUr &&
          other.matnAr == this.matnAr &&
          other.matnEn == this.matnEn &&
          other.matnUr == this.matnUr &&
          other.explanationAr == this.explanationAr &&
          other.explanationEn == this.explanationEn &&
          other.explanationUr == this.explanationUr &&
          other.benefitsAr == this.benefitsAr &&
          other.benefitsEn == this.benefitsEn &&
          other.benefitsUr == this.benefitsUr &&
          other.gradeAr == this.gradeAr &&
          other.gradeEn == this.gradeEn &&
          other.gradeUr == this.gradeUr &&
          other.takhrijAr == this.takhrijAr &&
          other.takhrijEn == this.takhrijEn &&
          other.takhrijUr == this.takhrijUr &&
          other.link == this.link);
}

class HadeethEncEntriesCompanion extends UpdateCompanion<HadeethEncEntry> {
  final Value<int> id;
  final Value<int> hadeethEncId;
  final Value<String> titleAr;
  final Value<String?> titleEn;
  final Value<String?> titleUr;
  final Value<String> matnAr;
  final Value<String?> matnEn;
  final Value<String?> matnUr;
  final Value<String?> explanationAr;
  final Value<String?> explanationEn;
  final Value<String?> explanationUr;
  final Value<String?> benefitsAr;
  final Value<String?> benefitsEn;
  final Value<String?> benefitsUr;
  final Value<String?> gradeAr;
  final Value<String?> gradeEn;
  final Value<String?> gradeUr;
  final Value<String?> takhrijAr;
  final Value<String?> takhrijEn;
  final Value<String?> takhrijUr;
  final Value<String?> link;
  const HadeethEncEntriesCompanion({
    this.id = const Value.absent(),
    this.hadeethEncId = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.titleEn = const Value.absent(),
    this.titleUr = const Value.absent(),
    this.matnAr = const Value.absent(),
    this.matnEn = const Value.absent(),
    this.matnUr = const Value.absent(),
    this.explanationAr = const Value.absent(),
    this.explanationEn = const Value.absent(),
    this.explanationUr = const Value.absent(),
    this.benefitsAr = const Value.absent(),
    this.benefitsEn = const Value.absent(),
    this.benefitsUr = const Value.absent(),
    this.gradeAr = const Value.absent(),
    this.gradeEn = const Value.absent(),
    this.gradeUr = const Value.absent(),
    this.takhrijAr = const Value.absent(),
    this.takhrijEn = const Value.absent(),
    this.takhrijUr = const Value.absent(),
    this.link = const Value.absent(),
  });
  HadeethEncEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int hadeethEncId,
    required String titleAr,
    this.titleEn = const Value.absent(),
    this.titleUr = const Value.absent(),
    required String matnAr,
    this.matnEn = const Value.absent(),
    this.matnUr = const Value.absent(),
    this.explanationAr = const Value.absent(),
    this.explanationEn = const Value.absent(),
    this.explanationUr = const Value.absent(),
    this.benefitsAr = const Value.absent(),
    this.benefitsEn = const Value.absent(),
    this.benefitsUr = const Value.absent(),
    this.gradeAr = const Value.absent(),
    this.gradeEn = const Value.absent(),
    this.gradeUr = const Value.absent(),
    this.takhrijAr = const Value.absent(),
    this.takhrijEn = const Value.absent(),
    this.takhrijUr = const Value.absent(),
    this.link = const Value.absent(),
  }) : hadeethEncId = Value(hadeethEncId),
       titleAr = Value(titleAr),
       matnAr = Value(matnAr);
  static Insertable<HadeethEncEntry> custom({
    Expression<int>? id,
    Expression<int>? hadeethEncId,
    Expression<String>? titleAr,
    Expression<String>? titleEn,
    Expression<String>? titleUr,
    Expression<String>? matnAr,
    Expression<String>? matnEn,
    Expression<String>? matnUr,
    Expression<String>? explanationAr,
    Expression<String>? explanationEn,
    Expression<String>? explanationUr,
    Expression<String>? benefitsAr,
    Expression<String>? benefitsEn,
    Expression<String>? benefitsUr,
    Expression<String>? gradeAr,
    Expression<String>? gradeEn,
    Expression<String>? gradeUr,
    Expression<String>? takhrijAr,
    Expression<String>? takhrijEn,
    Expression<String>? takhrijUr,
    Expression<String>? link,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (hadeethEncId != null) 'hadeeth_enc_id': hadeethEncId,
      if (titleAr != null) 'title_ar': titleAr,
      if (titleEn != null) 'title_en': titleEn,
      if (titleUr != null) 'title_ur': titleUr,
      if (matnAr != null) 'matn_ar': matnAr,
      if (matnEn != null) 'matn_en': matnEn,
      if (matnUr != null) 'matn_ur': matnUr,
      if (explanationAr != null) 'explanation_ar': explanationAr,
      if (explanationEn != null) 'explanation_en': explanationEn,
      if (explanationUr != null) 'explanation_ur': explanationUr,
      if (benefitsAr != null) 'benefits_ar': benefitsAr,
      if (benefitsEn != null) 'benefits_en': benefitsEn,
      if (benefitsUr != null) 'benefits_ur': benefitsUr,
      if (gradeAr != null) 'grade_ar': gradeAr,
      if (gradeEn != null) 'grade_en': gradeEn,
      if (gradeUr != null) 'grade_ur': gradeUr,
      if (takhrijAr != null) 'takhrij_ar': takhrijAr,
      if (takhrijEn != null) 'takhrij_en': takhrijEn,
      if (takhrijUr != null) 'takhrij_ur': takhrijUr,
      if (link != null) 'link': link,
    });
  }

  HadeethEncEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? hadeethEncId,
    Value<String>? titleAr,
    Value<String?>? titleEn,
    Value<String?>? titleUr,
    Value<String>? matnAr,
    Value<String?>? matnEn,
    Value<String?>? matnUr,
    Value<String?>? explanationAr,
    Value<String?>? explanationEn,
    Value<String?>? explanationUr,
    Value<String?>? benefitsAr,
    Value<String?>? benefitsEn,
    Value<String?>? benefitsUr,
    Value<String?>? gradeAr,
    Value<String?>? gradeEn,
    Value<String?>? gradeUr,
    Value<String?>? takhrijAr,
    Value<String?>? takhrijEn,
    Value<String?>? takhrijUr,
    Value<String?>? link,
  }) {
    return HadeethEncEntriesCompanion(
      id: id ?? this.id,
      hadeethEncId: hadeethEncId ?? this.hadeethEncId,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      titleUr: titleUr ?? this.titleUr,
      matnAr: matnAr ?? this.matnAr,
      matnEn: matnEn ?? this.matnEn,
      matnUr: matnUr ?? this.matnUr,
      explanationAr: explanationAr ?? this.explanationAr,
      explanationEn: explanationEn ?? this.explanationEn,
      explanationUr: explanationUr ?? this.explanationUr,
      benefitsAr: benefitsAr ?? this.benefitsAr,
      benefitsEn: benefitsEn ?? this.benefitsEn,
      benefitsUr: benefitsUr ?? this.benefitsUr,
      gradeAr: gradeAr ?? this.gradeAr,
      gradeEn: gradeEn ?? this.gradeEn,
      gradeUr: gradeUr ?? this.gradeUr,
      takhrijAr: takhrijAr ?? this.takhrijAr,
      takhrijEn: takhrijEn ?? this.takhrijEn,
      takhrijUr: takhrijUr ?? this.takhrijUr,
      link: link ?? this.link,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (hadeethEncId.present) {
      map['hadeeth_enc_id'] = Variable<int>(hadeethEncId.value);
    }
    if (titleAr.present) {
      map['title_ar'] = Variable<String>(titleAr.value);
    }
    if (titleEn.present) {
      map['title_en'] = Variable<String>(titleEn.value);
    }
    if (titleUr.present) {
      map['title_ur'] = Variable<String>(titleUr.value);
    }
    if (matnAr.present) {
      map['matn_ar'] = Variable<String>(matnAr.value);
    }
    if (matnEn.present) {
      map['matn_en'] = Variable<String>(matnEn.value);
    }
    if (matnUr.present) {
      map['matn_ur'] = Variable<String>(matnUr.value);
    }
    if (explanationAr.present) {
      map['explanation_ar'] = Variable<String>(explanationAr.value);
    }
    if (explanationEn.present) {
      map['explanation_en'] = Variable<String>(explanationEn.value);
    }
    if (explanationUr.present) {
      map['explanation_ur'] = Variable<String>(explanationUr.value);
    }
    if (benefitsAr.present) {
      map['benefits_ar'] = Variable<String>(benefitsAr.value);
    }
    if (benefitsEn.present) {
      map['benefits_en'] = Variable<String>(benefitsEn.value);
    }
    if (benefitsUr.present) {
      map['benefits_ur'] = Variable<String>(benefitsUr.value);
    }
    if (gradeAr.present) {
      map['grade_ar'] = Variable<String>(gradeAr.value);
    }
    if (gradeEn.present) {
      map['grade_en'] = Variable<String>(gradeEn.value);
    }
    if (gradeUr.present) {
      map['grade_ur'] = Variable<String>(gradeUr.value);
    }
    if (takhrijAr.present) {
      map['takhrij_ar'] = Variable<String>(takhrijAr.value);
    }
    if (takhrijEn.present) {
      map['takhrij_en'] = Variable<String>(takhrijEn.value);
    }
    if (takhrijUr.present) {
      map['takhrij_ur'] = Variable<String>(takhrijUr.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadeethEncEntriesCompanion(')
          ..write('id: $id, ')
          ..write('hadeethEncId: $hadeethEncId, ')
          ..write('titleAr: $titleAr, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleUr: $titleUr, ')
          ..write('matnAr: $matnAr, ')
          ..write('matnEn: $matnEn, ')
          ..write('matnUr: $matnUr, ')
          ..write('explanationAr: $explanationAr, ')
          ..write('explanationEn: $explanationEn, ')
          ..write('explanationUr: $explanationUr, ')
          ..write('benefitsAr: $benefitsAr, ')
          ..write('benefitsEn: $benefitsEn, ')
          ..write('benefitsUr: $benefitsUr, ')
          ..write('gradeAr: $gradeAr, ')
          ..write('gradeEn: $gradeEn, ')
          ..write('gradeUr: $gradeUr, ')
          ..write('takhrijAr: $takhrijAr, ')
          ..write('takhrijEn: $takhrijEn, ')
          ..write('takhrijUr: $takhrijUr, ')
          ..write('link: $link')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LicensesTable licenses = $LicensesTable(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  late final $TranslationsTable translations = $TranslationsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $ReadingProgressTable readingProgress = $ReadingProgressTable(
    this,
  );
  late final $PersonalNotesTable personalNotes = $PersonalNotesTable(this);
  late final $ReadingSessionsTable readingSessions = $ReadingSessionsTable(
    this,
  );
  late final $AppSettingsEntriesTable appSettingsEntries =
      $AppSettingsEntriesTable(this);
  late final $HadeethEncEntriesTable hadeethEncEntries =
      $HadeethEncEntriesTable(this);
  late final Index idxLicencesName = Index(
    'idx_licences_name',
    'CREATE INDEX idx_licences_name ON licenses (name)',
  );
  late final Index idxSourcesNameVersion = Index(
    'idx_sources_name_version',
    'CREATE INDEX idx_sources_name_version ON sources (name, dataset_version)',
  );
  late final Index idxSurahsSourceNumber = Index(
    'idx_surahs_source_number',
    'CREATE INDEX idx_surahs_source_number ON surahs (source_id, number)',
  );
  late final Index idxAyahsSurahNumber = Index(
    'idx_ayahs_surah_number',
    'CREATE INDEX idx_ayahs_surah_number ON ayahs (surah_id, ayah_number)',
  );
  late final Index idxAyahsJuz = Index(
    'idx_ayahs_juz',
    'CREATE INDEX idx_ayahs_juz ON ayahs (juz_number)',
  );
  late final Index idxTranslationsAyahLang = Index(
    'idx_translations_ayah_lang',
    'CREATE INDEX idx_translations_ayah_lang ON translations (ayah_id, language_code)',
  );
  late final Index idxBookmarksType = Index(
    'idx_bookmarks_type',
    'CREATE INDEX idx_bookmarks_type ON bookmarks (content_type)',
  );
  late final Index idxHadeethencSourceId = Index(
    'idx_hadeethenc_source_id',
    'CREATE INDEX idx_hadeethenc_source_id ON hadeeth_enc_entries (hadeeth_enc_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    licenses,
    sources,
    surahs,
    ayahs,
    translations,
    bookmarks,
    readingProgress,
    personalNotes,
    readingSessions,
    appSettingsEntries,
    hadeethEncEntries,
    idxLicencesName,
    idxSourcesNameVersion,
    idxSurahsSourceNumber,
    idxAyahsSurahNumber,
    idxAyahsJuz,
    idxTranslationsAyahLang,
    idxBookmarksType,
    idxHadeethencSourceId,
  ];
}

typedef $$LicensesTableCreateCompanionBuilder = LicensesCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> referenceUrl,
  required String termsSummary,
  Value<bool> redistributionOk,
});
typedef $$LicensesTableUpdateCompanionBuilder = LicensesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> referenceUrl,
  Value<String> termsSummary,
  Value<bool> redistributionOk,
});

final class $$LicensesTableReferences
    extends BaseReferences<_$AppDatabase, $LicensesTable, License> {
  $$LicensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SourcesTable, List<Source>> _sourcesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sources,
    aliasName: 'licenses__id__sources__license_id',
  );

  $$SourcesTableProcessedTableManager get sourcesRefs {
    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.licenseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TranslationsTable, List<Translation>>
  _translationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.translations,
    aliasName: 'licenses__id__translations__license_id',
  );

  $$TranslationsTableProcessedTableManager get translationsRefs {
    final manager = $$TranslationsTableTableManager(
      $_db,
      $_db.translations,
    ).filter((f) => f.licenseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_translationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LicensesTableFilterComposer
    extends Composer<_$AppDatabase, $LicensesTable> {
  $$LicensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceUrl => $composableBuilder(
    column: $table.referenceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termsSummary => $composableBuilder(
    column: $table.termsSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get redistributionOk => $composableBuilder(
    column: $table.redistributionOk,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sourcesRefs(
    Expression<bool> Function($$SourcesTableFilterComposer f) f,
  ) {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.licenseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> translationsRefs(
    Expression<bool> Function($$TranslationsTableFilterComposer f) f,
  ) {
    final $$TranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.translations,
      getReferencedColumn: (t) => t.licenseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranslationsTableFilterComposer(
            $db: $db,
            $table: $db.translations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LicensesTableOrderingComposer
    extends Composer<_$AppDatabase, $LicensesTable> {
  $$LicensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceUrl => $composableBuilder(
    column: $table.referenceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termsSummary => $composableBuilder(
    column: $table.termsSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get redistributionOk => $composableBuilder(
    column: $table.redistributionOk,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LicensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LicensesTable> {
  $$LicensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get referenceUrl => $composableBuilder(
    column: $table.referenceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get termsSummary => $composableBuilder(
    column: $table.termsSummary,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get redistributionOk => $composableBuilder(
    column: $table.redistributionOk,
    builder: (column) => column,
  );

  Expression<T> sourcesRefs<T extends Object>(
    Expression<T> Function($$SourcesTableAnnotationComposer a) f,
  ) {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.licenseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> translationsRefs<T extends Object>(
    Expression<T> Function($$TranslationsTableAnnotationComposer a) f,
  ) {
    final $$TranslationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.translations,
      getReferencedColumn: (t) => t.licenseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranslationsTableAnnotationComposer(
            $db: $db,
            $table: $db.translations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LicensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LicensesTable,
          License,
          $$LicensesTableFilterComposer,
          $$LicensesTableOrderingComposer,
          $$LicensesTableAnnotationComposer,
          $$LicensesTableCreateCompanionBuilder,
          $$LicensesTableUpdateCompanionBuilder,
          (License, $$LicensesTableReferences),
          License,
          PrefetchHooks Function({bool sourcesRefs, bool translationsRefs})
        > {
  $$LicensesTableTableManager(_$AppDatabase db, $LicensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LicensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LicensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LicensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> referenceUrl = const Value.absent(),
                Value<String> termsSummary = const Value.absent(),
                Value<bool> redistributionOk = const Value.absent(),
              }) => LicensesCompanion(
                id: id,
                name: name,
                referenceUrl: referenceUrl,
                termsSummary: termsSummary,
                redistributionOk: redistributionOk,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> referenceUrl = const Value.absent(),
                required String termsSummary,
                Value<bool> redistributionOk = const Value.absent(),
              }) => LicensesCompanion.insert(
                id: id,
                name: name,
                referenceUrl: referenceUrl,
                termsSummary: termsSummary,
                redistributionOk: redistributionOk,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LicensesTable, License>(table),
                  $$LicensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sourcesRefs = false, translationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sourcesRefs) db.sources,
                    if (translationsRefs) db.translations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          License,
                          $LicensesTable,
                          Source,
                          $SourcesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LicensesTableReferences
                              ._sourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LicensesTableReferences(
                                db,
                                table,
                                p0,
                              ).sourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'license_id',
                          typedResults: items,
                        ),
                      if (translationsRefs)
                        await $_getPrefetchedDataByColumns<
                          License,
                          $LicensesTable,
                          Translation,
                          $TranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LicensesTableReferences
                              ._translationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LicensesTableReferences(
                                db,
                                table,
                                p0,
                              ).translationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'license_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LicensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LicensesTable,
      License,
      $$LicensesTableFilterComposer,
      $$LicensesTableOrderingComposer,
      $$LicensesTableAnnotationComposer,
      $$LicensesTableCreateCompanionBuilder,
      $$LicensesTableUpdateCompanionBuilder,
      (License, $$LicensesTableReferences),
      License,
      PrefetchHooks Function({bool sourcesRefs, bool translationsRefs})
    >;
typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> url,
  required String datasetVersion,
  required String language,
  Value<String?> edition,
  required int licenseId,
  required String attribution,
  Value<String?> checksum,
  Value<String?> recordCountsJson,
  Value<DateTime?> verifiedAt,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> url,
  Value<String> datasetVersion,
  Value<String> language,
  Value<String?> edition,
  Value<int> licenseId,
  Value<String> attribution,
  Value<String?> checksum,
  Value<String?> recordCountsJson,
  Value<DateTime?> verifiedAt,
});

final class $$SourcesTableReferences
    extends BaseReferences<_$AppDatabase, $SourcesTable, Source> {
  $$SourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LicensesTable _licenseIdTable(_$AppDatabase db) =>
      db.licenses.createAlias('sources__license_id__licenses__id');

  $$LicensesTableProcessedTableManager get licenseId {
    final $_column = $_itemColumn<int>('license_id')!;

    final manager = $$LicensesTableTableManager(
      $_db,
      $_db.licenses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_licenseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SurahsTable, List<Surah>> _surahsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.surahs,
    aliasName: 'sources__id__surahs__source_id',
  );

  $$SurahsTableProcessedTableManager get surahsRefs {
    final manager = $$SurahsTableTableManager(
      $_db,
      $_db.surahs,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_surahsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AyahsTable, List<Ayah>> _ayahsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ayahs,
    aliasName: 'sources__id__ayahs__source_id',
  );

  $$AyahsTableProcessedTableManager get ayahsRefs {
    final manager = $$AyahsTableTableManager(
      $_db,
      $_db.ayahs,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ayahsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TranslationsTable, List<Translation>>
  _translationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.translations,
    aliasName: 'sources__id__translations__source_id',
  );

  $$TranslationsTableProcessedTableManager get translationsRefs {
    final manager = $$TranslationsTableTableManager(
      $_db,
      $_db.translations,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_translationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordCountsJson => $composableBuilder(
    column: $table.recordCountsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LicensesTableFilterComposer get licenseId {
    final $$LicensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.licenseId,
      referencedTable: $db.licenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicensesTableFilterComposer(
            $db: $db,
            $table: $db.licenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> surahsRefs(
    Expression<bool> Function($$SurahsTableFilterComposer f) f,
  ) {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableFilterComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ayahsRefs(
    Expression<bool> Function($$AyahsTableFilterComposer f) f,
  ) {
    final $$AyahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableFilterComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> translationsRefs(
    Expression<bool> Function($$TranslationsTableFilterComposer f) f,
  ) {
    final $$TranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.translations,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranslationsTableFilterComposer(
            $db: $db,
            $table: $db.translations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordCountsJson => $composableBuilder(
    column: $table.recordCountsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LicensesTableOrderingComposer get licenseId {
    final $$LicensesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.licenseId,
      referencedTable: $db.licenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicensesTableOrderingComposer(
            $db: $db,
            $table: $db.licenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumn<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<String> get recordCountsJson => $composableBuilder(
    column: $table.recordCountsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );

  $$LicensesTableAnnotationComposer get licenseId {
    final $$LicensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.licenseId,
      referencedTable: $db.licenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicensesTableAnnotationComposer(
            $db: $db,
            $table: $db.licenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> surahsRefs<T extends Object>(
    Expression<T> Function($$SurahsTableAnnotationComposer a) f,
  ) {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableAnnotationComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ayahsRefs<T extends Object>(
    Expression<T> Function($$AyahsTableAnnotationComposer a) f,
  ) {
    final $$AyahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableAnnotationComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> translationsRefs<T extends Object>(
    Expression<T> Function($$TranslationsTableAnnotationComposer a) f,
  ) {
    final $$TranslationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.translations,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranslationsTableAnnotationComposer(
            $db: $db,
            $table: $db.translations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourcesTable,
          Source,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (Source, $$SourcesTableReferences),
          Source,
          PrefetchHooks Function({
            bool licenseId,
            bool surahsRefs,
            bool ayahsRefs,
            bool translationsRefs,
          })
        > {
  $$SourcesTableTableManager(_$AppDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String> datasetVersion = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                Value<int> licenseId = const Value.absent(),
                Value<String> attribution = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<String?> recordCountsJson = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                name: name,
                url: url,
                datasetVersion: datasetVersion,
                language: language,
                edition: edition,
                licenseId: licenseId,
                attribution: attribution,
                checksum: checksum,
                recordCountsJson: recordCountsJson,
                verifiedAt: verifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> url = const Value.absent(),
                required String datasetVersion,
                required String language,
                Value<String?> edition = const Value.absent(),
                required int licenseId,
                required String attribution,
                Value<String?> checksum = const Value.absent(),
                Value<String?> recordCountsJson = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                name: name,
                url: url,
                datasetVersion: datasetVersion,
                language: language,
                edition: edition,
                licenseId: licenseId,
                attribution: attribution,
                checksum: checksum,
                recordCountsJson: recordCountsJson,
                verifiedAt: verifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, Source>(table),
                  $$SourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                licenseId = false,
                surahsRefs = false,
                ayahsRefs = false,
                translationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (surahsRefs) db.surahs,
                    if (ayahsRefs) db.ayahs,
                    if (translationsRefs) db.translations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (licenseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.licenseId,
                            referencedTable: $$SourcesTableReferences
                                ._licenseIdTable(db),
                            referencedColumn: $$SourcesTableReferences
                                ._licenseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (surahsRefs)
                        await $_getPrefetchedDataByColumns<
                          Source,
                          $SourcesTable,
                          Surah,
                          $SurahsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._surahsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).surahsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (ayahsRefs)
                        await $_getPrefetchedDataByColumns<
                          Source,
                          $SourcesTable,
                          Ayah,
                          $AyahsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._ayahsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(db, table, p0).ayahsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (translationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Source,
                          $SourcesTable,
                          Translation,
                          $TranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._translationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).translationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourcesTable,
      Source,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (Source, $$SourcesTableReferences),
      Source,
      PrefetchHooks Function({
        bool licenseId,
        bool surahsRefs,
        bool ayahsRefs,
        bool translationsRefs,
      })
    >;
typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required int sourceId,
  required int number,
  required String nameArabic,
  Value<String?> nameEnglish,
  Value<String?> transliteration,
  Value<String?> revelationType,
  required int ayahCount,
  Value<String?> bismillahText,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<int> sourceId,
  Value<int> number,
  Value<String> nameArabic,
  Value<String?> nameEnglish,
  Value<String?> transliteration,
  Value<String?> revelationType,
  Value<int> ayahCount,
  Value<String?> bismillahText,
});

final class $$SurahsTableReferences
    extends BaseReferences<_$AppDatabase, $SurahsTable, Surah> {
  $$SurahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('surahs__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AyahsTable, List<Ayah>> _ayahsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ayahs,
    aliasName: 'surahs__id__ayahs__surah_id',
  );

  $$AyahsTableProcessedTableManager get ayahsRefs {
    final manager = $$AyahsTableTableManager(
      $_db,
      $_db.ayahs,
    ).filter((f) => f.surahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ayahsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingProgressTable, List<ReadingProgressData>>
  _readingProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.readingProgress,
    aliasName: 'surahs__id__reading_progress__surah_id',
  );

  $$ReadingProgressTableProcessedTableManager get readingProgressRefs {
    final manager = $$ReadingProgressTableTableManager(
      $_db,
      $_db.readingProgress,
    ).filter((f) => f.surahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SurahsTableFilterComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEnglish => $composableBuilder(
    column: $table.nameEnglish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transliteration => $composableBuilder(
    column: $table.transliteration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bismillahText => $composableBuilder(
    column: $table.bismillahText,
    builder: (column) => ColumnFilters(column),
  );

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ayahsRefs(
    Expression<bool> Function($$AyahsTableFilterComposer f) f,
  ) {
    final $$AyahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableFilterComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressRefs(
    Expression<bool> Function($$ReadingProgressTableFilterComposer f) f,
  ) {
    final $$ReadingProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableFilterComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SurahsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEnglish => $composableBuilder(
    column: $table.nameEnglish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transliteration => $composableBuilder(
    column: $table.transliteration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bismillahText => $composableBuilder(
    column: $table.bismillahText,
    builder: (column) => ColumnOrderings(column),
  );

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEnglish => $composableBuilder(
    column: $table.nameEnglish,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transliteration => $composableBuilder(
    column: $table.transliteration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revelationType => $composableBuilder(
    column: $table.revelationType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<String> get bismillahText => $composableBuilder(
    column: $table.bismillahText,
    builder: (column) => column,
  );

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ayahsRefs<T extends Object>(
    Expression<T> Function($$AyahsTableAnnotationComposer a) f,
  ) {
    final $$AyahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableAnnotationComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.surahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SurahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SurahsTable,
          Surah,
          $$SurahsTableFilterComposer,
          $$SurahsTableOrderingComposer,
          $$SurahsTableAnnotationComposer,
          $$SurahsTableCreateCompanionBuilder,
          $$SurahsTableUpdateCompanionBuilder,
          (Surah, $$SurahsTableReferences),
          Surah,
          PrefetchHooks Function({
            bool sourceId,
            bool ayahsRefs,
            bool readingProgressRefs,
          })
        > {
  $$SurahsTableTableManager(_$AppDatabase db, $SurahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> nameArabic = const Value.absent(),
                Value<String?> nameEnglish = const Value.absent(),
                Value<String?> transliteration = const Value.absent(),
                Value<String?> revelationType = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
                Value<String?> bismillahText = const Value.absent(),
              }) => SurahsCompanion(
                id: id,
                sourceId: sourceId,
                number: number,
                nameArabic: nameArabic,
                nameEnglish: nameEnglish,
                transliteration: transliteration,
                revelationType: revelationType,
                ayahCount: ayahCount,
                bismillahText: bismillahText,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceId,
                required int number,
                required String nameArabic,
                Value<String?> nameEnglish = const Value.absent(),
                Value<String?> transliteration = const Value.absent(),
                Value<String?> revelationType = const Value.absent(),
                required int ayahCount,
                Value<String?> bismillahText = const Value.absent(),
              }) => SurahsCompanion.insert(
                id: id,
                sourceId: sourceId,
                number: number,
                nameArabic: nameArabic,
                nameEnglish: nameEnglish,
                transliteration: transliteration,
                revelationType: revelationType,
                ayahCount: ayahCount,
                bismillahText: bismillahText,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SurahsTable, Surah>(table),
                  $$SurahsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sourceId = false,
                ayahsRefs = false,
                readingProgressRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ayahsRefs) db.ayahs,
                    if (readingProgressRefs) db.readingProgress,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $$SurahsTableReferences
                                ._sourceIdTable(db),
                            referencedColumn: $$SurahsTableReferences
                                ._sourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ayahsRefs)
                        await $_getPrefetchedDataByColumns<
                          Surah,
                          $SurahsTable,
                          Ayah,
                          $AyahsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SurahsTableReferences
                              ._ayahsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SurahsTableReferences(db, table, p0).ayahsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'surah_id',
                          typedResults: items,
                        ),
                      if (readingProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          Surah,
                          $SurahsTable,
                          ReadingProgressData,
                          $ReadingProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$SurahsTableReferences
                              ._readingProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SurahsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'surah_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SurahsTable,
      Surah,
      $$SurahsTableFilterComposer,
      $$SurahsTableOrderingComposer,
      $$SurahsTableAnnotationComposer,
      $$SurahsTableCreateCompanionBuilder,
      $$SurahsTableUpdateCompanionBuilder,
      (Surah, $$SurahsTableReferences),
      Surah,
      PrefetchHooks Function({
        bool sourceId,
        bool ayahsRefs,
        bool readingProgressRefs,
      })
    >;
typedef $$AyahsTableCreateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  required int surahId,
  required int sourceId,
  required int ayahNumber,
  required String arabicText,
  Value<int?> juzNumber,
  Value<int?> hizbNumber,
  Value<int?> pageNumber,
  required String datasetVersion,
});
typedef $$AyahsTableUpdateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> sourceId,
  Value<int> ayahNumber,
  Value<String> arabicText,
  Value<int?> juzNumber,
  Value<int?> hizbNumber,
  Value<int?> pageNumber,
  Value<String> datasetVersion,
});

final class $$AyahsTableReferences
    extends BaseReferences<_$AppDatabase, $AyahsTable, Ayah> {
  $$AyahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SurahsTable _surahIdTable(_$AppDatabase db) =>
      db.surahs.createAlias('ayahs__surah_id__surahs__id');

  $$SurahsTableProcessedTableManager get surahId {
    final $_column = $_itemColumn<int>('surah_id')!;

    final manager = $$SurahsTableTableManager(
      $_db,
      $_db.surahs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('ayahs__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TranslationsTable, List<Translation>>
  _translationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.translations,
    aliasName: 'ayahs__id__translations__ayah_id',
  );

  $$TranslationsTableProcessedTableManager get translationsRefs {
    final manager = $$TranslationsTableTableManager(
      $_db,
      $_db.translations,
    ).filter((f) => f.ayahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_translationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AyahsTableFilterComposer extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabicText => $composableBuilder(
    column: $table.arabicText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$SurahsTableFilterComposer get surahId {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableFilterComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> translationsRefs(
    Expression<bool> Function($$TranslationsTableFilterComposer f) f,
  ) {
    final $$TranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.translations,
      getReferencedColumn: (t) => t.ayahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranslationsTableFilterComposer(
            $db: $db,
            $table: $db.translations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AyahsTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabicText => $composableBuilder(
    column: $table.arabicText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$SurahsTableOrderingComposer get surahId {
    final $$SurahsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableOrderingComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get arabicText => $composableBuilder(
    column: $table.arabicText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => column,
  );

  $$SurahsTableAnnotationComposer get surahId {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableAnnotationComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> translationsRefs<T extends Object>(
    Expression<T> Function($$TranslationsTableAnnotationComposer a) f,
  ) {
    final $$TranslationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.translations,
      getReferencedColumn: (t) => t.ayahId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranslationsTableAnnotationComposer(
            $db: $db,
            $table: $db.translations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AyahsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AyahsTable,
          Ayah,
          $$AyahsTableFilterComposer,
          $$AyahsTableOrderingComposer,
          $$AyahsTableAnnotationComposer,
          $$AyahsTableCreateCompanionBuilder,
          $$AyahsTableUpdateCompanionBuilder,
          (Ayah, $$AyahsTableReferences),
          Ayah,
          PrefetchHooks Function({
            bool surahId,
            bool sourceId,
            bool translationsRefs,
          })
        > {
  $$AyahsTableTableManager(_$AppDatabase db, $AyahsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<String> arabicText = const Value.absent(),
                Value<int?> juzNumber = const Value.absent(),
                Value<int?> hizbNumber = const Value.absent(),
                Value<int?> pageNumber = const Value.absent(),
                Value<String> datasetVersion = const Value.absent(),
              }) => AyahsCompanion(
                id: id,
                surahId: surahId,
                sourceId: sourceId,
                ayahNumber: ayahNumber,
                arabicText: arabicText,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                pageNumber: pageNumber,
                datasetVersion: datasetVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surahId,
                required int sourceId,
                required int ayahNumber,
                required String arabicText,
                Value<int?> juzNumber = const Value.absent(),
                Value<int?> hizbNumber = const Value.absent(),
                Value<int?> pageNumber = const Value.absent(),
                required String datasetVersion,
              }) => AyahsCompanion.insert(
                id: id,
                surahId: surahId,
                sourceId: sourceId,
                ayahNumber: ayahNumber,
                arabicText: arabicText,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                pageNumber: pageNumber,
                datasetVersion: datasetVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyahsTable, Ayah>(table),
                  $$AyahsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({surahId = false, sourceId = false, translationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (translationsRefs) db.translations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (surahId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.surahId,
                            referencedTable: $$AyahsTableReferences
                                ._surahIdTable(db),
                            referencedColumn: $$AyahsTableReferences
                                ._surahIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $$AyahsTableReferences
                                ._sourceIdTable(db),
                            referencedColumn: $$AyahsTableReferences
                                ._sourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (translationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Ayah,
                          $AyahsTable,
                          Translation,
                          $TranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AyahsTableReferences
                              ._translationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AyahsTableReferences(
                                db,
                                table,
                                p0,
                              ).translationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ayah_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AyahsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AyahsTable,
      Ayah,
      $$AyahsTableFilterComposer,
      $$AyahsTableOrderingComposer,
      $$AyahsTableAnnotationComposer,
      $$AyahsTableCreateCompanionBuilder,
      $$AyahsTableUpdateCompanionBuilder,
      (Ayah, $$AyahsTableReferences),
      Ayah,
      PrefetchHooks Function({
        bool surahId,
        bool sourceId,
        bool translationsRefs,
      })
    >;
typedef $$TranslationsTableCreateCompanionBuilder =
    TranslationsCompanion Function({
      Value<int> id,
      required int ayahId,
      required int sourceId,
      required int licenseId,
      required String languageCode,
      required String translator,
      required String translationText,
      Value<String?> edition,
    });
typedef $$TranslationsTableUpdateCompanionBuilder =
    TranslationsCompanion Function({
      Value<int> id,
      Value<int> ayahId,
      Value<int> sourceId,
      Value<int> licenseId,
      Value<String> languageCode,
      Value<String> translator,
      Value<String> translationText,
      Value<String?> edition,
    });

final class $$TranslationsTableReferences
    extends BaseReferences<_$AppDatabase, $TranslationsTable, Translation> {
  $$TranslationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AyahsTable _ayahIdTable(_$AppDatabase db) =>
      db.ayahs.createAlias('translations__ayah_id__ayahs__id');

  $$AyahsTableProcessedTableManager get ayahId {
    final $_column = $_itemColumn<int>('ayah_id')!;

    final manager = $$AyahsTableTableManager(
      $_db,
      $_db.ayahs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ayahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('translations__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LicensesTable _licenseIdTable(_$AppDatabase db) =>
      db.licenses.createAlias('translations__license_id__licenses__id');

  $$LicensesTableProcessedTableManager get licenseId {
    final $_column = $_itemColumn<int>('license_id')!;

    final manager = $$LicensesTableTableManager(
      $_db,
      $_db.licenses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_licenseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $TranslationsTable> {
  $$TranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translator => $composableBuilder(
    column: $table.translator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  $$AyahsTableFilterComposer get ayahId {
    final $$AyahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ayahId,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableFilterComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LicensesTableFilterComposer get licenseId {
    final $$LicensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.licenseId,
      referencedTable: $db.licenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicensesTableFilterComposer(
            $db: $db,
            $table: $db.licenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranslationsTable> {
  $$TranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translator => $composableBuilder(
    column: $table.translator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  $$AyahsTableOrderingComposer get ayahId {
    final $$AyahsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ayahId,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableOrderingComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LicensesTableOrderingComposer get licenseId {
    final $$LicensesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.licenseId,
      referencedTable: $db.licenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicensesTableOrderingComposer(
            $db: $db,
            $table: $db.licenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranslationsTable> {
  $$TranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translator => $composableBuilder(
    column: $table.translator,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  $$AyahsTableAnnotationComposer get ayahId {
    final $$AyahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ayahId,
      referencedTable: $db.ayahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AyahsTableAnnotationComposer(
            $db: $db,
            $table: $db.ayahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LicensesTableAnnotationComposer get licenseId {
    final $$LicensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.licenseId,
      referencedTable: $db.licenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LicensesTableAnnotationComposer(
            $db: $db,
            $table: $db.licenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranslationsTable,
          Translation,
          $$TranslationsTableFilterComposer,
          $$TranslationsTableOrderingComposer,
          $$TranslationsTableAnnotationComposer,
          $$TranslationsTableCreateCompanionBuilder,
          $$TranslationsTableUpdateCompanionBuilder,
          (Translation, $$TranslationsTableReferences),
          Translation,
          PrefetchHooks Function({bool ayahId, bool sourceId, bool licenseId})
        > {
  $$TranslationsTableTableManager(_$AppDatabase db, $TranslationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<int> licenseId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> translator = const Value.absent(),
                Value<String> translationText = const Value.absent(),
                Value<String?> edition = const Value.absent(),
              }) => TranslationsCompanion(
                id: id,
                ayahId: ayahId,
                sourceId: sourceId,
                licenseId: licenseId,
                languageCode: languageCode,
                translator: translator,
                translationText: translationText,
                edition: edition,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ayahId,
                required int sourceId,
                required int licenseId,
                required String languageCode,
                required String translator,
                required String translationText,
                Value<String?> edition = const Value.absent(),
              }) => TranslationsCompanion.insert(
                id: id,
                ayahId: ayahId,
                sourceId: sourceId,
                licenseId: licenseId,
                languageCode: languageCode,
                translator: translator,
                translationText: translationText,
                edition: edition,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TranslationsTable, Translation>(table),
                  $$TranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({ayahId = false, sourceId = false, licenseId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (ayahId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ayahId,
                            referencedTable: $$TranslationsTableReferences
                                ._ayahIdTable(db),
                            referencedColumn: $$TranslationsTableReferences
                                ._ayahIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $$TranslationsTableReferences
                                ._sourceIdTable(db),
                            referencedColumn: $$TranslationsTableReferences
                                ._sourceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (licenseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.licenseId,
                            referencedTable: $$TranslationsTableReferences
                                ._licenseIdTable(db),
                            referencedColumn: $$TranslationsTableReferences
                                ._licenseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$TranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranslationsTable,
      Translation,
      $$TranslationsTableFilterComposer,
      $$TranslationsTableOrderingComposer,
      $$TranslationsTableAnnotationComposer,
      $$TranslationsTableCreateCompanionBuilder,
      $$TranslationsTableUpdateCompanionBuilder,
      (Translation, $$TranslationsTableReferences),
      Translation,
      PrefetchHooks Function({bool ayahId, bool sourceId, bool licenseId})
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required String contentType,
  required int contentId,
  required DateTime createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String> contentType,
  Value<int> contentId,
  Value<DateTime> createdAt,
});

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contentId =>
      $composableBuilder(column: $table.contentId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                contentType: contentType,
                contentId: contentId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String contentType,
                required int contentId,
                required DateTime createdAt,
              }) => BookmarksCompanion.insert(
                id: id,
                contentType: contentType,
                contentId: contentId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$ReadingProgressTableCreateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<int> id,
      required int surahId,
      required int ayahNumber,
      required DateTime lastReadAt,
      Value<bool> explicitlyMarkedRead,
    });
typedef $$ReadingProgressTableUpdateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<int> id,
      Value<int> surahId,
      Value<int> ayahNumber,
      Value<DateTime> lastReadAt,
      Value<bool> explicitlyMarkedRead,
    });

final class $$ReadingProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressData
        > {
  $$ReadingProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SurahsTable _surahIdTable(_$AppDatabase db) =>
      db.surahs.createAlias('reading_progress__surah_id__surahs__id');

  $$SurahsTableProcessedTableManager get surahId {
    final $_column = $_itemColumn<int>('surah_id')!;

    final manager = $$SurahsTableTableManager(
      $_db,
      $_db.surahs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get explicitlyMarkedRead => $composableBuilder(
    column: $table.explicitlyMarkedRead,
    builder: (column) => ColumnFilters(column),
  );

  $$SurahsTableFilterComposer get surahId {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableFilterComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get explicitlyMarkedRead => $composableBuilder(
    column: $table.explicitlyMarkedRead,
    builder: (column) => ColumnOrderings(column),
  );

  $$SurahsTableOrderingComposer get surahId {
    final $$SurahsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableOrderingComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get explicitlyMarkedRead => $composableBuilder(
    column: $table.explicitlyMarkedRead,
    builder: (column) => column,
  );

  $$SurahsTableAnnotationComposer get surahId {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surahId,
      referencedTable: $db.surahs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurahsTableAnnotationComposer(
            $db: $db,
            $table: $db.surahs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressData,
          $$ReadingProgressTableFilterComposer,
          $$ReadingProgressTableOrderingComposer,
          $$ReadingProgressTableAnnotationComposer,
          $$ReadingProgressTableCreateCompanionBuilder,
          $$ReadingProgressTableUpdateCompanionBuilder,
          (ReadingProgressData, $$ReadingProgressTableReferences),
          ReadingProgressData,
          PrefetchHooks Function({bool surahId})
        > {
  $$ReadingProgressTableTableManager(
    _$AppDatabase db,
    $ReadingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surahId = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<DateTime> lastReadAt = const Value.absent(),
                Value<bool> explicitlyMarkedRead = const Value.absent(),
              }) => ReadingProgressCompanion(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                lastReadAt: lastReadAt,
                explicitlyMarkedRead: explicitlyMarkedRead,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surahId,
                required int ayahNumber,
                required DateTime lastReadAt,
                Value<bool> explicitlyMarkedRead = const Value.absent(),
              }) => ReadingProgressCompanion.insert(
                id: id,
                surahId: surahId,
                ayahNumber: ayahNumber,
                lastReadAt: lastReadAt,
                explicitlyMarkedRead: explicitlyMarkedRead,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingProgressTable, ReadingProgressData>(
                    table,
                  ),
                  $$ReadingProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({surahId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (surahId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.surahId,
                        referencedTable: $$ReadingProgressTableReferences
                            ._surahIdTable(db),
                        referencedColumn: $$ReadingProgressTableReferences
                            ._surahIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingProgressTable,
      ReadingProgressData,
      $$ReadingProgressTableFilterComposer,
      $$ReadingProgressTableOrderingComposer,
      $$ReadingProgressTableAnnotationComposer,
      $$ReadingProgressTableCreateCompanionBuilder,
      $$ReadingProgressTableUpdateCompanionBuilder,
      (ReadingProgressData, $$ReadingProgressTableReferences),
      ReadingProgressData,
      PrefetchHooks Function({bool surahId})
    >;
typedef $$PersonalNotesTableCreateCompanionBuilder =
    PersonalNotesCompanion Function({
      Value<int> id,
      required String contentType,
      required int contentId,
      required String note,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$PersonalNotesTableUpdateCompanionBuilder =
    PersonalNotesCompanion Function({
      Value<int> id,
      Value<String> contentType,
      Value<int> contentId,
      Value<String> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$PersonalNotesTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalNotesTable> {
  $$PersonalNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalNotesTable> {
  $$PersonalNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalNotesTable> {
  $$PersonalNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contentId =>
      $composableBuilder(column: $table.contentId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PersonalNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalNotesTable,
          PersonalNote,
          $$PersonalNotesTableFilterComposer,
          $$PersonalNotesTableOrderingComposer,
          $$PersonalNotesTableAnnotationComposer,
          $$PersonalNotesTableCreateCompanionBuilder,
          $$PersonalNotesTableUpdateCompanionBuilder,
          (
            PersonalNote,
            BaseReferences<_$AppDatabase, $PersonalNotesTable, PersonalNote>,
          ),
          PersonalNote,
          PrefetchHooks Function()
        > {
  $$PersonalNotesTableTableManager(_$AppDatabase db, $PersonalNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PersonalNotesCompanion(
                id: id,
                contentType: contentType,
                contentId: contentId,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String contentType,
                required int contentId,
                required String note,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PersonalNotesCompanion.insert(
                id: id,
                contentType: contentType,
                contentId: contentId,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalNotesTable, PersonalNote>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonalNotesTable,
                    PersonalNote
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalNotesTable,
      PersonalNote,
      $$PersonalNotesTableFilterComposer,
      $$PersonalNotesTableOrderingComposer,
      $$PersonalNotesTableAnnotationComposer,
      $$PersonalNotesTableCreateCompanionBuilder,
      $$PersonalNotesTableUpdateCompanionBuilder,
      (
        PersonalNote,
        BaseReferences<_$AppDatabase, $PersonalNotesTable, PersonalNote>,
      ),
      PersonalNote,
      PrefetchHooks Function()
    >;
typedef $$ReadingSessionsTableCreateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<int> id,
      required String startPosition,
      required String endPosition,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
    });
typedef $$ReadingSessionsTableUpdateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<int> id,
      Value<String> startPosition,
      Value<String> endPosition,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
    });

class $$ReadingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);
}

class $$ReadingSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingSessionsTable,
          ReadingSession,
          $$ReadingSessionsTableFilterComposer,
          $$ReadingSessionsTableOrderingComposer,
          $$ReadingSessionsTableAnnotationComposer,
          $$ReadingSessionsTableCreateCompanionBuilder,
          $$ReadingSessionsTableUpdateCompanionBuilder,
          (
            ReadingSession,
            BaseReferences<
              _$AppDatabase,
              $ReadingSessionsTable,
              ReadingSession
            >,
          ),
          ReadingSession,
          PrefetchHooks Function()
        > {
  $$ReadingSessionsTableTableManager(
    _$AppDatabase db,
    $ReadingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> startPosition = const Value.absent(),
                Value<String> endPosition = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
              }) => ReadingSessionsCompanion(
                id: id,
                startPosition: startPosition,
                endPosition: endPosition,
                startedAt: startedAt,
                endedAt: endedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String startPosition,
                required String endPosition,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
              }) => ReadingSessionsCompanion.insert(
                id: id,
                startPosition: startPosition,
                endPosition: endPosition,
                startedAt: startedAt,
                endedAt: endedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingSessionsTable, ReadingSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingSessionsTable,
                    ReadingSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingSessionsTable,
      ReadingSession,
      $$ReadingSessionsTableFilterComposer,
      $$ReadingSessionsTableOrderingComposer,
      $$ReadingSessionsTableAnnotationComposer,
      $$ReadingSessionsTableCreateCompanionBuilder,
      $$ReadingSessionsTableUpdateCompanionBuilder,
      (
        ReadingSession,
        BaseReferences<_$AppDatabase, $ReadingSessionsTable, ReadingSession>,
      ),
      ReadingSession,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsEntriesTableCreateCompanionBuilder =
    AppSettingsEntriesCompanion Function({
      Value<int> id,
      required String settingsKey,
      required String value,
    });
typedef $$AppSettingsEntriesTableUpdateCompanionBuilder =
    AppSettingsEntriesCompanion Function({
      Value<int> id,
      Value<String> settingsKey,
      Value<String> value,
    });

class $$AppSettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsKey => $composableBuilder(
    column: $table.settingsKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsKey => $composableBuilder(
    column: $table.settingsKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get settingsKey => $composableBuilder(
    column: $table.settingsKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsEntriesTable,
          AppSettingsEntry,
          $$AppSettingsEntriesTableFilterComposer,
          $$AppSettingsEntriesTableOrderingComposer,
          $$AppSettingsEntriesTableAnnotationComposer,
          $$AppSettingsEntriesTableCreateCompanionBuilder,
          $$AppSettingsEntriesTableUpdateCompanionBuilder,
          (
            AppSettingsEntry,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsEntriesTable,
              AppSettingsEntry
            >,
          ),
          AppSettingsEntry,
          PrefetchHooks Function()
        > {
  $$AppSettingsEntriesTableTableManager(
    _$AppDatabase db,
    $AppSettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> settingsKey = const Value.absent(),
                Value<String> value = const Value.absent(),
              }) => AppSettingsEntriesCompanion(
                id: id,
                settingsKey: settingsKey,
                value: value,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String settingsKey,
                required String value,
              }) => AppSettingsEntriesCompanion.insert(
                id: id,
                settingsKey: settingsKey,
                value: value,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsEntriesTable, AppSettingsEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsEntriesTable,
                    AppSettingsEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsEntriesTable,
      AppSettingsEntry,
      $$AppSettingsEntriesTableFilterComposer,
      $$AppSettingsEntriesTableOrderingComposer,
      $$AppSettingsEntriesTableAnnotationComposer,
      $$AppSettingsEntriesTableCreateCompanionBuilder,
      $$AppSettingsEntriesTableUpdateCompanionBuilder,
      (
        AppSettingsEntry,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsEntriesTable,
          AppSettingsEntry
        >,
      ),
      AppSettingsEntry,
      PrefetchHooks Function()
    >;
typedef $$HadeethEncEntriesTableCreateCompanionBuilder =
    HadeethEncEntriesCompanion Function({
      Value<int> id,
      required int hadeethEncId,
      required String titleAr,
      Value<String?> titleEn,
      Value<String?> titleUr,
      required String matnAr,
      Value<String?> matnEn,
      Value<String?> matnUr,
      Value<String?> explanationAr,
      Value<String?> explanationEn,
      Value<String?> explanationUr,
      Value<String?> benefitsAr,
      Value<String?> benefitsEn,
      Value<String?> benefitsUr,
      Value<String?> gradeAr,
      Value<String?> gradeEn,
      Value<String?> gradeUr,
      Value<String?> takhrijAr,
      Value<String?> takhrijEn,
      Value<String?> takhrijUr,
      Value<String?> link,
    });
typedef $$HadeethEncEntriesTableUpdateCompanionBuilder =
    HadeethEncEntriesCompanion Function({
      Value<int> id,
      Value<int> hadeethEncId,
      Value<String> titleAr,
      Value<String?> titleEn,
      Value<String?> titleUr,
      Value<String> matnAr,
      Value<String?> matnEn,
      Value<String?> matnUr,
      Value<String?> explanationAr,
      Value<String?> explanationEn,
      Value<String?> explanationUr,
      Value<String?> benefitsAr,
      Value<String?> benefitsEn,
      Value<String?> benefitsUr,
      Value<String?> gradeAr,
      Value<String?> gradeEn,
      Value<String?> gradeUr,
      Value<String?> takhrijAr,
      Value<String?> takhrijEn,
      Value<String?> takhrijUr,
      Value<String?> link,
    });

class $$HadeethEncEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $HadeethEncEntriesTable> {
  $$HadeethEncEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadeethEncId => $composableBuilder(
    column: $table.hadeethEncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleUr => $composableBuilder(
    column: $table.titleUr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matnAr => $composableBuilder(
    column: $table.matnAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matnEn => $composableBuilder(
    column: $table.matnEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matnUr => $composableBuilder(
    column: $table.matnUr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationAr => $composableBuilder(
    column: $table.explanationAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationEn => $composableBuilder(
    column: $table.explanationEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationUr => $composableBuilder(
    column: $table.explanationUr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get benefitsAr => $composableBuilder(
    column: $table.benefitsAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get benefitsEn => $composableBuilder(
    column: $table.benefitsEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get benefitsUr => $composableBuilder(
    column: $table.benefitsUr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeAr => $composableBuilder(
    column: $table.gradeAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeEn => $composableBuilder(
    column: $table.gradeEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeUr => $composableBuilder(
    column: $table.gradeUr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takhrijAr => $composableBuilder(
    column: $table.takhrijAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takhrijEn => $composableBuilder(
    column: $table.takhrijEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takhrijUr => $composableBuilder(
    column: $table.takhrijUr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HadeethEncEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $HadeethEncEntriesTable> {
  $$HadeethEncEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadeethEncId => $composableBuilder(
    column: $table.hadeethEncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleUr => $composableBuilder(
    column: $table.titleUr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matnAr => $composableBuilder(
    column: $table.matnAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matnEn => $composableBuilder(
    column: $table.matnEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matnUr => $composableBuilder(
    column: $table.matnUr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationAr => $composableBuilder(
    column: $table.explanationAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationEn => $composableBuilder(
    column: $table.explanationEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationUr => $composableBuilder(
    column: $table.explanationUr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get benefitsAr => $composableBuilder(
    column: $table.benefitsAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get benefitsEn => $composableBuilder(
    column: $table.benefitsEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get benefitsUr => $composableBuilder(
    column: $table.benefitsUr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeAr => $composableBuilder(
    column: $table.gradeAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeEn => $composableBuilder(
    column: $table.gradeEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeUr => $composableBuilder(
    column: $table.gradeUr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takhrijAr => $composableBuilder(
    column: $table.takhrijAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takhrijEn => $composableBuilder(
    column: $table.takhrijEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takhrijUr => $composableBuilder(
    column: $table.takhrijUr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HadeethEncEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HadeethEncEntriesTable> {
  $$HadeethEncEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get hadeethEncId => $composableBuilder(
    column: $table.hadeethEncId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get titleUr =>
      $composableBuilder(column: $table.titleUr, builder: (column) => column);

  GeneratedColumn<String> get matnAr =>
      $composableBuilder(column: $table.matnAr, builder: (column) => column);

  GeneratedColumn<String> get matnEn =>
      $composableBuilder(column: $table.matnEn, builder: (column) => column);

  GeneratedColumn<String> get matnUr =>
      $composableBuilder(column: $table.matnUr, builder: (column) => column);

  GeneratedColumn<String> get explanationAr => $composableBuilder(
    column: $table.explanationAr,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationEn => $composableBuilder(
    column: $table.explanationEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationUr => $composableBuilder(
    column: $table.explanationUr,
    builder: (column) => column,
  );

  GeneratedColumn<String> get benefitsAr => $composableBuilder(
    column: $table.benefitsAr,
    builder: (column) => column,
  );

  GeneratedColumn<String> get benefitsEn => $composableBuilder(
    column: $table.benefitsEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get benefitsUr => $composableBuilder(
    column: $table.benefitsUr,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradeAr =>
      $composableBuilder(column: $table.gradeAr, builder: (column) => column);

  GeneratedColumn<String> get gradeEn =>
      $composableBuilder(column: $table.gradeEn, builder: (column) => column);

  GeneratedColumn<String> get gradeUr =>
      $composableBuilder(column: $table.gradeUr, builder: (column) => column);

  GeneratedColumn<String> get takhrijAr =>
      $composableBuilder(column: $table.takhrijAr, builder: (column) => column);

  GeneratedColumn<String> get takhrijEn =>
      $composableBuilder(column: $table.takhrijEn, builder: (column) => column);

  GeneratedColumn<String> get takhrijUr =>
      $composableBuilder(column: $table.takhrijUr, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);
}

class $$HadeethEncEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HadeethEncEntriesTable,
          HadeethEncEntry,
          $$HadeethEncEntriesTableFilterComposer,
          $$HadeethEncEntriesTableOrderingComposer,
          $$HadeethEncEntriesTableAnnotationComposer,
          $$HadeethEncEntriesTableCreateCompanionBuilder,
          $$HadeethEncEntriesTableUpdateCompanionBuilder,
          (
            HadeethEncEntry,
            BaseReferences<
              _$AppDatabase,
              $HadeethEncEntriesTable,
              HadeethEncEntry
            >,
          ),
          HadeethEncEntry,
          PrefetchHooks Function()
        > {
  $$HadeethEncEntriesTableTableManager(
    _$AppDatabase db,
    $HadeethEncEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HadeethEncEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HadeethEncEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HadeethEncEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> hadeethEncId = const Value.absent(),
                Value<String> titleAr = const Value.absent(),
                Value<String?> titleEn = const Value.absent(),
                Value<String?> titleUr = const Value.absent(),
                Value<String> matnAr = const Value.absent(),
                Value<String?> matnEn = const Value.absent(),
                Value<String?> matnUr = const Value.absent(),
                Value<String?> explanationAr = const Value.absent(),
                Value<String?> explanationEn = const Value.absent(),
                Value<String?> explanationUr = const Value.absent(),
                Value<String?> benefitsAr = const Value.absent(),
                Value<String?> benefitsEn = const Value.absent(),
                Value<String?> benefitsUr = const Value.absent(),
                Value<String?> gradeAr = const Value.absent(),
                Value<String?> gradeEn = const Value.absent(),
                Value<String?> gradeUr = const Value.absent(),
                Value<String?> takhrijAr = const Value.absent(),
                Value<String?> takhrijEn = const Value.absent(),
                Value<String?> takhrijUr = const Value.absent(),
                Value<String?> link = const Value.absent(),
              }) => HadeethEncEntriesCompanion(
                id: id,
                hadeethEncId: hadeethEncId,
                titleAr: titleAr,
                titleEn: titleEn,
                titleUr: titleUr,
                matnAr: matnAr,
                matnEn: matnEn,
                matnUr: matnUr,
                explanationAr: explanationAr,
                explanationEn: explanationEn,
                explanationUr: explanationUr,
                benefitsAr: benefitsAr,
                benefitsEn: benefitsEn,
                benefitsUr: benefitsUr,
                gradeAr: gradeAr,
                gradeEn: gradeEn,
                gradeUr: gradeUr,
                takhrijAr: takhrijAr,
                takhrijEn: takhrijEn,
                takhrijUr: takhrijUr,
                link: link,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int hadeethEncId,
                required String titleAr,
                Value<String?> titleEn = const Value.absent(),
                Value<String?> titleUr = const Value.absent(),
                required String matnAr,
                Value<String?> matnEn = const Value.absent(),
                Value<String?> matnUr = const Value.absent(),
                Value<String?> explanationAr = const Value.absent(),
                Value<String?> explanationEn = const Value.absent(),
                Value<String?> explanationUr = const Value.absent(),
                Value<String?> benefitsAr = const Value.absent(),
                Value<String?> benefitsEn = const Value.absent(),
                Value<String?> benefitsUr = const Value.absent(),
                Value<String?> gradeAr = const Value.absent(),
                Value<String?> gradeEn = const Value.absent(),
                Value<String?> gradeUr = const Value.absent(),
                Value<String?> takhrijAr = const Value.absent(),
                Value<String?> takhrijEn = const Value.absent(),
                Value<String?> takhrijUr = const Value.absent(),
                Value<String?> link = const Value.absent(),
              }) => HadeethEncEntriesCompanion.insert(
                id: id,
                hadeethEncId: hadeethEncId,
                titleAr: titleAr,
                titleEn: titleEn,
                titleUr: titleUr,
                matnAr: matnAr,
                matnEn: matnEn,
                matnUr: matnUr,
                explanationAr: explanationAr,
                explanationEn: explanationEn,
                explanationUr: explanationUr,
                benefitsAr: benefitsAr,
                benefitsEn: benefitsEn,
                benefitsUr: benefitsUr,
                gradeAr: gradeAr,
                gradeEn: gradeEn,
                gradeUr: gradeUr,
                takhrijAr: takhrijAr,
                takhrijEn: takhrijEn,
                takhrijUr: takhrijUr,
                link: link,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HadeethEncEntriesTable, HadeethEncEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HadeethEncEntriesTable,
                    HadeethEncEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HadeethEncEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HadeethEncEntriesTable,
      HadeethEncEntry,
      $$HadeethEncEntriesTableFilterComposer,
      $$HadeethEncEntriesTableOrderingComposer,
      $$HadeethEncEntriesTableAnnotationComposer,
      $$HadeethEncEntriesTableCreateCompanionBuilder,
      $$HadeethEncEntriesTableUpdateCompanionBuilder,
      (
        HadeethEncEntry,
        BaseReferences<_$AppDatabase, $HadeethEncEntriesTable, HadeethEncEntry>,
      ),
      HadeethEncEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LicensesTableTableManager get licenses =>
      $$LicensesTableTableManager(_db, _db.licenses);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
  $$TranslationsTableTableManager get translations =>
      $$TranslationsTableTableManager(_db, _db.translations);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
  $$PersonalNotesTableTableManager get personalNotes =>
      $$PersonalNotesTableTableManager(_db, _db.personalNotes);
  $$ReadingSessionsTableTableManager get readingSessions =>
      $$ReadingSessionsTableTableManager(_db, _db.readingSessions);
  $$AppSettingsEntriesTableTableManager get appSettingsEntries =>
      $$AppSettingsEntriesTableTableManager(_db, _db.appSettingsEntries);
  $$HadeethEncEntriesTableTableManager get hadeethEncEntries =>
      $$HadeethEncEntriesTableTableManager(_db, _db.hadeethEncEntries);
}
