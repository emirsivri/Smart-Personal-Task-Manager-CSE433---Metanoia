// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $UserAccountsTable extends UserAccounts
    with TableInfo<$UserAccountsTable, UserAccountRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserAccountsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($UserAccountsTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authProviderMeta = const VerificationMeta(
    'authProvider',
  );
  @override
  late final GeneratedColumn<String> authProvider = GeneratedColumn<String>(
    'auth_provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeklyReviewDayMeta = const VerificationMeta(
    'weeklyReviewDay',
  );
  @override
  late final GeneratedColumn<String> weeklyReviewDay = GeneratedColumn<String>(
    'weekly_review_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Sunday'),
  );
  static const VerificationMeta _weeklyReviewTimeMeta = const VerificationMeta(
    'weeklyReviewTime',
  );
  @override
  late final GeneratedColumn<String> weeklyReviewTime = GeneratedColumn<String>(
    'weekly_review_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('19:00'),
  );
  static const VerificationMeta _reviewReminderEnabledMeta =
      const VerificationMeta('reviewReminderEnabled');
  @override
  late final GeneratedColumn<bool> reviewReminderEnabled =
      GeneratedColumn<bool>(
        'review_reminder_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("review_reminder_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> lastReviewAt =
      GeneratedColumn<String>(
        'last_review_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($UserAccountsTable.$converterlastReviewAtn);
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    name,
    email,
    authProvider,
    weeklyReviewDay,
    weeklyReviewTime,
    reviewReminderEnabled,
    lastReviewAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_account';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserAccountRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('auth_provider')) {
      context.handle(
        _authProviderMeta,
        authProvider.isAcceptableOrUnknown(
          data['auth_provider']!,
          _authProviderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authProviderMeta);
    }
    if (data.containsKey('weekly_review_day')) {
      context.handle(
        _weeklyReviewDayMeta,
        weeklyReviewDay.isAcceptableOrUnknown(
          data['weekly_review_day']!,
          _weeklyReviewDayMeta,
        ),
      );
    }
    if (data.containsKey('weekly_review_time')) {
      context.handle(
        _weeklyReviewTimeMeta,
        weeklyReviewTime.isAcceptableOrUnknown(
          data['weekly_review_time']!,
          _weeklyReviewTimeMeta,
        ),
      );
    }
    if (data.containsKey('review_reminder_enabled')) {
      context.handle(
        _reviewReminderEnabledMeta,
        reviewReminderEnabled.isAcceptableOrUnknown(
          data['review_reminder_enabled']!,
          _reviewReminderEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {email},
  ];
  @override
  UserAccountRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserAccountRecord(
      updatedAt: $UserAccountsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      authProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_provider'],
      )!,
      weeklyReviewDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekly_review_day'],
      )!,
      weeklyReviewTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekly_review_time'],
      )!,
      reviewReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review_reminder_enabled'],
      )!,
      lastReviewAt: $UserAccountsTable.$converterlastReviewAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_review_at'],
        ),
      ),
    );
  }

  @override
  $UserAccountsTable createAlias(String alias) {
    return $UserAccountsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterlastReviewAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime?, String?, String?>
  $converterlastReviewAtn = JsonTypeConverter2.asNullable(
    $converterlastReviewAt,
  );
}

class UserAccountRecord extends DataClass
    implements Insertable<UserAccountRecord> {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String name;
  final String email;
  final String authProvider;
  final String weeklyReviewDay;
  final String weeklyReviewTime;
  final bool reviewReminderEnabled;
  final DateTime? lastReviewAt;
  const UserAccountRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.name,
    required this.email,
    required this.authProvider,
    required this.weeklyReviewDay,
    required this.weeklyReviewTime,
    required this.reviewReminderEnabled,
    this.lastReviewAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $UserAccountsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['auth_provider'] = Variable<String>(authProvider);
    map['weekly_review_day'] = Variable<String>(weeklyReviewDay);
    map['weekly_review_time'] = Variable<String>(weeklyReviewTime);
    map['review_reminder_enabled'] = Variable<bool>(reviewReminderEnabled);
    if (!nullToAbsent || lastReviewAt != null) {
      map['last_review_at'] = Variable<String>(
        $UserAccountsTable.$converterlastReviewAtn.toSql(lastReviewAt),
      );
    }
    return map;
  }

  UserAccountsCompanion toCompanion(bool nullToAbsent) {
    return UserAccountsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
      email: Value(email),
      authProvider: Value(authProvider),
      weeklyReviewDay: Value(weeklyReviewDay),
      weeklyReviewTime: Value(weeklyReviewTime),
      reviewReminderEnabled: Value(reviewReminderEnabled),
      lastReviewAt: lastReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewAt),
    );
  }

  factory UserAccountRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserAccountRecord(
      updatedAt: $UserAccountsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      authProvider: serializer.fromJson<String>(json['auth_provider']),
      weeklyReviewDay: serializer.fromJson<String>(json['weekly_review_day']),
      weeklyReviewTime: serializer.fromJson<String>(json['weekly_review_time']),
      reviewReminderEnabled: serializer.fromJson<bool>(
        json['review_reminder_enabled'],
      ),
      lastReviewAt: $UserAccountsTable.$converterlastReviewAtn.fromJson(
        serializer.fromJson<String?>(json['last_review_at']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $UserAccountsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'auth_provider': serializer.toJson<String>(authProvider),
      'weekly_review_day': serializer.toJson<String>(weeklyReviewDay),
      'weekly_review_time': serializer.toJson<String>(weeklyReviewTime),
      'review_reminder_enabled': serializer.toJson<bool>(reviewReminderEnabled),
      'last_review_at': serializer.toJson<String?>(
        $UserAccountsTable.$converterlastReviewAtn.toJson(lastReviewAt),
      ),
    };
  }

  UserAccountRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? name,
    String? email,
    String? authProvider,
    String? weeklyReviewDay,
    String? weeklyReviewTime,
    bool? reviewReminderEnabled,
    Value<DateTime?> lastReviewAt = const Value.absent(),
  }) => UserAccountRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    authProvider: authProvider ?? this.authProvider,
    weeklyReviewDay: weeklyReviewDay ?? this.weeklyReviewDay,
    weeklyReviewTime: weeklyReviewTime ?? this.weeklyReviewTime,
    reviewReminderEnabled: reviewReminderEnabled ?? this.reviewReminderEnabled,
    lastReviewAt: lastReviewAt.present ? lastReviewAt.value : this.lastReviewAt,
  );
  UserAccountRecord copyWithCompanion(UserAccountsCompanion data) {
    return UserAccountRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      authProvider: data.authProvider.present
          ? data.authProvider.value
          : this.authProvider,
      weeklyReviewDay: data.weeklyReviewDay.present
          ? data.weeklyReviewDay.value
          : this.weeklyReviewDay,
      weeklyReviewTime: data.weeklyReviewTime.present
          ? data.weeklyReviewTime.value
          : this.weeklyReviewTime,
      reviewReminderEnabled: data.reviewReminderEnabled.present
          ? data.reviewReminderEnabled.value
          : this.reviewReminderEnabled,
      lastReviewAt: data.lastReviewAt.present
          ? data.lastReviewAt.value
          : this.lastReviewAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserAccountRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('authProvider: $authProvider, ')
          ..write('weeklyReviewDay: $weeklyReviewDay, ')
          ..write('weeklyReviewTime: $weeklyReviewTime, ')
          ..write('reviewReminderEnabled: $reviewReminderEnabled, ')
          ..write('lastReviewAt: $lastReviewAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    name,
    email,
    authProvider,
    weeklyReviewDay,
    weeklyReviewTime,
    reviewReminderEnabled,
    lastReviewAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserAccountRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.authProvider == this.authProvider &&
          other.weeklyReviewDay == this.weeklyReviewDay &&
          other.weeklyReviewTime == this.weeklyReviewTime &&
          other.reviewReminderEnabled == this.reviewReminderEnabled &&
          other.lastReviewAt == this.lastReviewAt);
}

class UserAccountsCompanion extends UpdateCompanion<UserAccountRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<String> email;
  final Value<String> authProvider;
  final Value<String> weeklyReviewDay;
  final Value<String> weeklyReviewTime;
  final Value<bool> reviewReminderEnabled;
  final Value<DateTime?> lastReviewAt;
  final Value<int> rowid;
  const UserAccountsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.authProvider = const Value.absent(),
    this.weeklyReviewDay = const Value.absent(),
    this.weeklyReviewTime = const Value.absent(),
    this.reviewReminderEnabled = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserAccountsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String name,
    required String email,
    required String authProvider,
    this.weeklyReviewDay = const Value.absent(),
    this.weeklyReviewTime = const Value.absent(),
    this.reviewReminderEnabled = const Value.absent(),
    this.lastReviewAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       name = Value(name),
       email = Value(email),
       authProvider = Value(authProvider);
  static Insertable<UserAccountRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? authProvider,
    Expression<String>? weeklyReviewDay,
    Expression<String>? weeklyReviewTime,
    Expression<bool>? reviewReminderEnabled,
    Expression<String>? lastReviewAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (authProvider != null) 'auth_provider': authProvider,
      if (weeklyReviewDay != null) 'weekly_review_day': weeklyReviewDay,
      if (weeklyReviewTime != null) 'weekly_review_time': weeklyReviewTime,
      if (reviewReminderEnabled != null)
        'review_reminder_enabled': reviewReminderEnabled,
      if (lastReviewAt != null) 'last_review_at': lastReviewAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserAccountsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<String>? email,
    Value<String>? authProvider,
    Value<String>? weeklyReviewDay,
    Value<String>? weeklyReviewTime,
    Value<bool>? reviewReminderEnabled,
    Value<DateTime?>? lastReviewAt,
    Value<int>? rowid,
  }) {
    return UserAccountsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      authProvider: authProvider ?? this.authProvider,
      weeklyReviewDay: weeklyReviewDay ?? this.weeklyReviewDay,
      weeklyReviewTime: weeklyReviewTime ?? this.weeklyReviewTime,
      reviewReminderEnabled:
          reviewReminderEnabled ?? this.reviewReminderEnabled,
      lastReviewAt: lastReviewAt ?? this.lastReviewAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $UserAccountsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (authProvider.present) {
      map['auth_provider'] = Variable<String>(authProvider.value);
    }
    if (weeklyReviewDay.present) {
      map['weekly_review_day'] = Variable<String>(weeklyReviewDay.value);
    }
    if (weeklyReviewTime.present) {
      map['weekly_review_time'] = Variable<String>(weeklyReviewTime.value);
    }
    if (reviewReminderEnabled.present) {
      map['review_reminder_enabled'] = Variable<bool>(
        reviewReminderEnabled.value,
      );
    }
    if (lastReviewAt.present) {
      map['last_review_at'] = Variable<String>(
        $UserAccountsTable.$converterlastReviewAtn.toSql(lastReviewAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserAccountsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('authProvider: $authProvider, ')
          ..write('weeklyReviewDay: $weeklyReviewDay, ')
          ..write('weeklyReviewTime: $weeklyReviewTime, ')
          ..write('reviewReminderEnabled: $reviewReminderEnabled, ')
          ..write('lastReviewAt: $lastReviewAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MissionStatementsTable extends MissionStatements
    with TableInfo<$MissionStatementsTable, MissionStatementRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionStatementsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MissionStatementsTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _currentVersionMeta = const VerificationMeta(
    'currentVersion',
  );
  @override
  late final GeneratedColumn<int> currentVersion = GeneratedColumn<int>(
    'current_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> lastUpdated =
      GeneratedColumn<String>(
        'last_updated',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MissionStatementsTable.$converterlastUpdated);
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    currentVersion,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mission_statement';
  @override
  VerificationContext validateIntegrity(
    Insertable<MissionStatementRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('current_version')) {
      context.handle(
        _currentVersionMeta,
        currentVersion.isAcceptableOrUnknown(
          data['current_version']!,
          _currentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId},
  ];
  @override
  MissionStatementRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionStatementRecord(
      updatedAt: $MissionStatementsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      currentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_version'],
      )!,
      lastUpdated: $MissionStatementsTable.$converterlastUpdated.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_updated'],
        )!,
      ),
    );
  }

  @override
  $MissionStatementsTable createAlias(String alias) {
    return $MissionStatementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterlastUpdated =
      const UtcDateTimeConverter();
}

class MissionStatementRecord extends DataClass
    implements Insertable<MissionStatementRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final int currentVersion;
  final DateTime lastUpdated;
  const MissionStatementRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.currentVersion,
    required this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $MissionStatementsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['current_version'] = Variable<int>(currentVersion);
    {
      map['last_updated'] = Variable<String>(
        $MissionStatementsTable.$converterlastUpdated.toSql(lastUpdated),
      );
    }
    return map;
  }

  MissionStatementsCompanion toCompanion(bool nullToAbsent) {
    return MissionStatementsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      currentVersion: Value(currentVersion),
      lastUpdated: Value(lastUpdated),
    );
  }

  factory MissionStatementRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionStatementRecord(
      updatedAt: $MissionStatementsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      currentVersion: serializer.fromJson<int>(json['current_version']),
      lastUpdated: $MissionStatementsTable.$converterlastUpdated.fromJson(
        serializer.fromJson<String>(json['last_updated']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $MissionStatementsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'current_version': serializer.toJson<int>(currentVersion),
      'last_updated': serializer.toJson<String>(
        $MissionStatementsTable.$converterlastUpdated.toJson(lastUpdated),
      ),
    };
  }

  MissionStatementRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    int? currentVersion,
    DateTime? lastUpdated,
  }) => MissionStatementRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    currentVersion: currentVersion ?? this.currentVersion,
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );
  MissionStatementRecord copyWithCompanion(MissionStatementsCompanion data) {
    return MissionStatementRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      currentVersion: data.currentVersion.present
          ? data.currentVersion.value
          : this.currentVersion,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionStatementRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    currentVersion,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionStatementRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.currentVersion == this.currentVersion &&
          other.lastUpdated == this.lastUpdated);
}

class MissionStatementsCompanion
    extends UpdateCompanion<MissionStatementRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<int> currentVersion;
  final Value<DateTime> lastUpdated;
  final Value<int> rowid;
  const MissionStatementsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.currentVersion = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionStatementsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required int currentVersion,
    required DateTime lastUpdated,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       currentVersion = Value(currentVersion),
       lastUpdated = Value(lastUpdated);
  static Insertable<MissionStatementRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<int>? currentVersion,
    Expression<String>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (currentVersion != null) 'current_version': currentVersion,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionStatementsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<int>? currentVersion,
    Value<DateTime>? lastUpdated,
    Value<int>? rowid,
  }) {
    return MissionStatementsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      currentVersion: currentVersion ?? this.currentVersion,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $MissionStatementsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (currentVersion.present) {
      map['current_version'] = Variable<int>(currentVersion.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<String>(
        $MissionStatementsTable.$converterlastUpdated.toSql(lastUpdated.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionStatementsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MissionStatementVersionsTable extends MissionStatementVersions
    with
        TableInfo<
          $MissionStatementVersionsTable,
          MissionStatementVersionRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionStatementVersionsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $MissionStatementVersionsTable.$converterupdatedAt,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _missionStatementIdMeta =
      const VerificationMeta('missionStatementId');
  @override
  late final GeneratedColumn<String> missionStatementId =
      GeneratedColumn<String>(
        'mission_statement_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES mission_statement (id)',
        ),
      );
  static const VerificationMeta _versionNoMeta = const VerificationMeta(
    'versionNo',
  );
  @override
  late final GeneratedColumn<int> versionNo = GeneratedColumn<int>(
    'version_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $MissionStatementVersionsTable.$convertercreatedAt,
      );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    missionStatementId,
    versionNo,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mission_statement_version';
  @override
  VerificationContext validateIntegrity(
    Insertable<MissionStatementVersionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('mission_statement_id')) {
      context.handle(
        _missionStatementIdMeta,
        missionStatementId.isAcceptableOrUnknown(
          data['mission_statement_id']!,
          _missionStatementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_missionStatementIdMeta);
    }
    if (data.containsKey('version_no')) {
      context.handle(
        _versionNoMeta,
        versionNo.isAcceptableOrUnknown(data['version_no']!, _versionNoMeta),
      );
    } else if (isInserting) {
      context.missing(_versionNoMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {missionStatementId, versionNo},
  ];
  @override
  MissionStatementVersionRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionStatementVersionRecord(
      updatedAt: $MissionStatementVersionsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      missionStatementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_statement_id'],
      )!,
      versionNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_no'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      createdAt: $MissionStatementVersionsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $MissionStatementVersionsTable createAlias(String alias) {
    return $MissionStatementVersionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $convertercreatedAt =
      const UtcDateTimeConverter();
}

class MissionStatementVersionRecord extends DataClass
    implements Insertable<MissionStatementVersionRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String missionStatementId;
  final int versionNo;
  final String content;
  final DateTime createdAt;
  const MissionStatementVersionRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.missionStatementId,
    required this.versionNo,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $MissionStatementVersionsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['mission_statement_id'] = Variable<String>(missionStatementId);
    map['version_no'] = Variable<int>(versionNo);
    map['text'] = Variable<String>(content);
    {
      map['created_at'] = Variable<String>(
        $MissionStatementVersionsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  MissionStatementVersionsCompanion toCompanion(bool nullToAbsent) {
    return MissionStatementVersionsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      missionStatementId: Value(missionStatementId),
      versionNo: Value(versionNo),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory MissionStatementVersionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionStatementVersionRecord(
      updatedAt: $MissionStatementVersionsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      missionStatementId: serializer.fromJson<String>(
        json['mission_statement_id'],
      ),
      versionNo: serializer.fromJson<int>(json['version_no']),
      content: serializer.fromJson<String>(json['text']),
      createdAt: $MissionStatementVersionsTable.$convertercreatedAt.fromJson(
        serializer.fromJson<String>(json['created_at']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $MissionStatementVersionsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'mission_statement_id': serializer.toJson<String>(missionStatementId),
      'version_no': serializer.toJson<int>(versionNo),
      'text': serializer.toJson<String>(content),
      'created_at': serializer.toJson<String>(
        $MissionStatementVersionsTable.$convertercreatedAt.toJson(createdAt),
      ),
    };
  }

  MissionStatementVersionRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? missionStatementId,
    int? versionNo,
    String? content,
    DateTime? createdAt,
  }) => MissionStatementVersionRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    missionStatementId: missionStatementId ?? this.missionStatementId,
    versionNo: versionNo ?? this.versionNo,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  MissionStatementVersionRecord copyWithCompanion(
    MissionStatementVersionsCompanion data,
  ) {
    return MissionStatementVersionRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      missionStatementId: data.missionStatementId.present
          ? data.missionStatementId.value
          : this.missionStatementId,
      versionNo: data.versionNo.present ? data.versionNo.value : this.versionNo,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionStatementVersionRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('missionStatementId: $missionStatementId, ')
          ..write('versionNo: $versionNo, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    missionStatementId,
    versionNo,
    content,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionStatementVersionRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.missionStatementId == this.missionStatementId &&
          other.versionNo == this.versionNo &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class MissionStatementVersionsCompanion
    extends UpdateCompanion<MissionStatementVersionRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> missionStatementId;
  final Value<int> versionNo;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MissionStatementVersionsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.missionStatementId = const Value.absent(),
    this.versionNo = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionStatementVersionsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String missionStatementId,
    required int versionNo,
    required String content,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       missionStatementId = Value(missionStatementId),
       versionNo = Value(versionNo),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<MissionStatementVersionRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? missionStatementId,
    Expression<int>? versionNo,
    Expression<String>? content,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (missionStatementId != null)
        'mission_statement_id': missionStatementId,
      if (versionNo != null) 'version_no': versionNo,
      if (content != null) 'text': content,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionStatementVersionsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? missionStatementId,
    Value<int>? versionNo,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MissionStatementVersionsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      missionStatementId: missionStatementId ?? this.missionStatementId,
      versionNo: versionNo ?? this.versionNo,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $MissionStatementVersionsTable.$converterupdatedAt.toSql(
          updatedAt.value,
        ),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (missionStatementId.present) {
      map['mission_statement_id'] = Variable<String>(missionStatementId.value);
    }
    if (versionNo.present) {
      map['version_no'] = Variable<int>(versionNo.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $MissionStatementVersionsTable.$convertercreatedAt.toSql(
          createdAt.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionStatementVersionsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('missionStatementId: $missionStatementId, ')
          ..write('versionNo: $versionNo, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusAreasTable extends FocusAreas
    with TableInfo<$FocusAreasTable, FocusAreaRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusAreasTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FocusAreasTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _missionStatementIdMeta =
      const VerificationMeta('missionStatementId');
  @override
  late final GeneratedColumn<String> missionStatementId =
      GeneratedColumn<String>(
        'mission_statement_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES mission_statement (id)',
        ),
      );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    missionStatementId,
    name,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_area';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusAreaRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('mission_statement_id')) {
      context.handle(
        _missionStatementIdMeta,
        missionStatementId.isAcceptableOrUnknown(
          data['mission_statement_id']!,
          _missionStatementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_missionStatementIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusAreaRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusAreaRecord(
      updatedAt: $FocusAreasTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      missionStatementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_statement_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
    );
  }

  @override
  $FocusAreasTable createAlias(String alias) {
    return $FocusAreasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class FocusAreaRecord extends DataClass
    implements Insertable<FocusAreaRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String missionStatementId;
  final String name;
  final String description;
  const FocusAreaRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.missionStatementId,
    required this.name,
    required this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $FocusAreasTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['mission_statement_id'] = Variable<String>(missionStatementId);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    return map;
  }

  FocusAreasCompanion toCompanion(bool nullToAbsent) {
    return FocusAreasCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      missionStatementId: Value(missionStatementId),
      name: Value(name),
      description: Value(description),
    );
  }

  factory FocusAreaRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusAreaRecord(
      updatedAt: $FocusAreasTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      missionStatementId: serializer.fromJson<String>(
        json['mission_statement_id'],
      ),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $FocusAreasTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'mission_statement_id': serializer.toJson<String>(missionStatementId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
    };
  }

  FocusAreaRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? missionStatementId,
    String? name,
    String? description,
  }) => FocusAreaRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    missionStatementId: missionStatementId ?? this.missionStatementId,
    name: name ?? this.name,
    description: description ?? this.description,
  );
  FocusAreaRecord copyWithCompanion(FocusAreasCompanion data) {
    return FocusAreaRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      missionStatementId: data.missionStatementId.present
          ? data.missionStatementId.value
          : this.missionStatementId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusAreaRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('missionStatementId: $missionStatementId, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    missionStatementId,
    name,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusAreaRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.missionStatementId == this.missionStatementId &&
          other.name == this.name &&
          other.description == this.description);
}

class FocusAreasCompanion extends UpdateCompanion<FocusAreaRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> missionStatementId;
  final Value<String> name;
  final Value<String> description;
  final Value<int> rowid;
  const FocusAreasCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.missionStatementId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusAreasCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String missionStatementId,
    required String name,
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       missionStatementId = Value(missionStatementId),
       name = Value(name);
  static Insertable<FocusAreaRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? missionStatementId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (missionStatementId != null)
        'mission_statement_id': missionStatementId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusAreasCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? missionStatementId,
    Value<String>? name,
    Value<String>? description,
    Value<int>? rowid,
  }) {
    return FocusAreasCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      missionStatementId: missionStatementId ?? this.missionStatementId,
      name: name ?? this.name,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $FocusAreasTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (missionStatementId.present) {
      map['mission_statement_id'] = Variable<String>(missionStatementId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusAreasCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('missionStatementId: $missionStatementId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TasksTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TasksTable.$converterdueDaten);
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quadrantMeta = const VerificationMeta(
    'quadrant',
  );
  @override
  late final GeneratedColumn<String> quadrant = GeneratedColumn<String>(
    'quadrant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextActionMeta = const VerificationMeta(
    'nextAction',
  );
  @override
  late final GeneratedColumn<bool> nextAction = GeneratedColumn<bool>(
    'next_action',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("next_action" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _missionStatementIdMeta =
      const VerificationMeta('missionStatementId');
  @override
  late final GeneratedColumn<String> missionStatementId =
      GeneratedColumn<String>(
        'mission_statement_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES mission_statement (id)',
        ),
      );
  static const VerificationMeta _focusAreaIdMeta = const VerificationMeta(
    'focusAreaId',
  );
  @override
  late final GeneratedColumn<String> focusAreaId = GeneratedColumn<String>(
    'focus_area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES focus_area (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _sourceAppointmentRefMeta =
      const VerificationMeta('sourceAppointmentRef');
  @override
  late final GeneratedColumn<String> sourceAppointmentRef =
      GeneratedColumn<String>(
        'source_appointment_ref',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    title,
    description,
    dueDate,
    location,
    priority,
    status,
    quadrant,
    nextAction,
    archived,
    missionStatementId,
    focusAreaId,
    sourceAppointmentRef,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('quadrant')) {
      context.handle(
        _quadrantMeta,
        quadrant.isAcceptableOrUnknown(data['quadrant']!, _quadrantMeta),
      );
    }
    if (data.containsKey('next_action')) {
      context.handle(
        _nextActionMeta,
        nextAction.isAcceptableOrUnknown(data['next_action']!, _nextActionMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('mission_statement_id')) {
      context.handle(
        _missionStatementIdMeta,
        missionStatementId.isAcceptableOrUnknown(
          data['mission_statement_id']!,
          _missionStatementIdMeta,
        ),
      );
    }
    if (data.containsKey('focus_area_id')) {
      context.handle(
        _focusAreaIdMeta,
        focusAreaId.isAcceptableOrUnknown(
          data['focus_area_id']!,
          _focusAreaIdMeta,
        ),
      );
    }
    if (data.containsKey('source_appointment_ref')) {
      context.handle(
        _sourceAppointmentRefMeta,
        sourceAppointmentRef.isAcceptableOrUnknown(
          data['source_appointment_ref']!,
          _sourceAppointmentRefMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRecord(
      updatedAt: $TasksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      dueDate: $TasksTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      quadrant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quadrant'],
      ),
      nextAction: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}next_action'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      missionStatementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_statement_id'],
      ),
      focusAreaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_area_id'],
      ),
      sourceAppointmentRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_appointment_ref'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterdueDate =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime?, String?, String?> $converterdueDaten =
      JsonTypeConverter2.asNullable($converterdueDate);
}

class TaskRecord extends DataClass
    implements Insertable<TaskRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final DateTime? dueDate;
  final String? location;
  final String priority;
  final String status;
  final String? quadrant;
  final bool nextAction;
  final bool archived;
  final String? missionStatementId;
  final String? focusAreaId;
  final String? sourceAppointmentRef;
  const TaskRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    this.dueDate,
    this.location,
    required this.priority,
    required this.status,
    this.quadrant,
    required this.nextAction,
    required this.archived,
    this.missionStatementId,
    this.focusAreaId,
    this.sourceAppointmentRef,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $TasksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $TasksTable.$converterdueDaten.toSql(dueDate),
      );
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || quadrant != null) {
      map['quadrant'] = Variable<String>(quadrant);
    }
    map['next_action'] = Variable<bool>(nextAction);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || missionStatementId != null) {
      map['mission_statement_id'] = Variable<String>(missionStatementId);
    }
    if (!nullToAbsent || focusAreaId != null) {
      map['focus_area_id'] = Variable<String>(focusAreaId);
    }
    if (!nullToAbsent || sourceAppointmentRef != null) {
      map['source_appointment_ref'] = Variable<String>(sourceAppointmentRef);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      title: Value(title),
      description: Value(description),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      priority: Value(priority),
      status: Value(status),
      quadrant: quadrant == null && nullToAbsent
          ? const Value.absent()
          : Value(quadrant),
      nextAction: Value(nextAction),
      archived: Value(archived),
      missionStatementId: missionStatementId == null && nullToAbsent
          ? const Value.absent()
          : Value(missionStatementId),
      focusAreaId: focusAreaId == null && nullToAbsent
          ? const Value.absent()
          : Value(focusAreaId),
      sourceAppointmentRef: sourceAppointmentRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceAppointmentRef),
    );
  }

  factory TaskRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRecord(
      updatedAt: $TasksTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      dueDate: $TasksTable.$converterdueDaten.fromJson(
        serializer.fromJson<String?>(json['due_date']),
      ),
      location: serializer.fromJson<String?>(json['location']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      quadrant: serializer.fromJson<String?>(json['quadrant']),
      nextAction: serializer.fromJson<bool>(json['next_action']),
      archived: serializer.fromJson<bool>(json['archived']),
      missionStatementId: serializer.fromJson<String?>(
        json['mission_statement_id'],
      ),
      focusAreaId: serializer.fromJson<String?>(json['focus_area_id']),
      sourceAppointmentRef: serializer.fromJson<String?>(
        json['source_appointment_ref'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $TasksTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'due_date': serializer.toJson<String?>(
        $TasksTable.$converterdueDaten.toJson(dueDate),
      ),
      'location': serializer.toJson<String?>(location),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'quadrant': serializer.toJson<String?>(quadrant),
      'next_action': serializer.toJson<bool>(nextAction),
      'archived': serializer.toJson<bool>(archived),
      'mission_statement_id': serializer.toJson<String?>(missionStatementId),
      'focus_area_id': serializer.toJson<String?>(focusAreaId),
      'source_appointment_ref': serializer.toJson<String?>(
        sourceAppointmentRef,
      ),
    };
  }

  TaskRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? title,
    String? description,
    Value<DateTime?> dueDate = const Value.absent(),
    Value<String?> location = const Value.absent(),
    String? priority,
    String? status,
    Value<String?> quadrant = const Value.absent(),
    bool? nextAction,
    bool? archived,
    Value<String?> missionStatementId = const Value.absent(),
    Value<String?> focusAreaId = const Value.absent(),
    Value<String?> sourceAppointmentRef = const Value.absent(),
  }) => TaskRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    title: title ?? this.title,
    description: description ?? this.description,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    location: location.present ? location.value : this.location,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    quadrant: quadrant.present ? quadrant.value : this.quadrant,
    nextAction: nextAction ?? this.nextAction,
    archived: archived ?? this.archived,
    missionStatementId: missionStatementId.present
        ? missionStatementId.value
        : this.missionStatementId,
    focusAreaId: focusAreaId.present ? focusAreaId.value : this.focusAreaId,
    sourceAppointmentRef: sourceAppointmentRef.present
        ? sourceAppointmentRef.value
        : this.sourceAppointmentRef,
  );
  TaskRecord copyWithCompanion(TasksCompanion data) {
    return TaskRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      location: data.location.present ? data.location.value : this.location,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      quadrant: data.quadrant.present ? data.quadrant.value : this.quadrant,
      nextAction: data.nextAction.present
          ? data.nextAction.value
          : this.nextAction,
      archived: data.archived.present ? data.archived.value : this.archived,
      missionStatementId: data.missionStatementId.present
          ? data.missionStatementId.value
          : this.missionStatementId,
      focusAreaId: data.focusAreaId.present
          ? data.focusAreaId.value
          : this.focusAreaId,
      sourceAppointmentRef: data.sourceAppointmentRef.present
          ? data.sourceAppointmentRef.value
          : this.sourceAppointmentRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('dueDate: $dueDate, ')
          ..write('location: $location, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('quadrant: $quadrant, ')
          ..write('nextAction: $nextAction, ')
          ..write('archived: $archived, ')
          ..write('missionStatementId: $missionStatementId, ')
          ..write('focusAreaId: $focusAreaId, ')
          ..write('sourceAppointmentRef: $sourceAppointmentRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    title,
    description,
    dueDate,
    location,
    priority,
    status,
    quadrant,
    nextAction,
    archived,
    missionStatementId,
    focusAreaId,
    sourceAppointmentRef,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.title == this.title &&
          other.description == this.description &&
          other.dueDate == this.dueDate &&
          other.location == this.location &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.quadrant == this.quadrant &&
          other.nextAction == this.nextAction &&
          other.archived == this.archived &&
          other.missionStatementId == this.missionStatementId &&
          other.focusAreaId == this.focusAreaId &&
          other.sourceAppointmentRef == this.sourceAppointmentRef);
}

class TasksCompanion extends UpdateCompanion<TaskRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> title;
  final Value<String> description;
  final Value<DateTime?> dueDate;
  final Value<String?> location;
  final Value<String> priority;
  final Value<String> status;
  final Value<String?> quadrant;
  final Value<bool> nextAction;
  final Value<bool> archived;
  final Value<String?> missionStatementId;
  final Value<String?> focusAreaId;
  final Value<String?> sourceAppointmentRef;
  final Value<int> rowid;
  const TasksCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.location = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.quadrant = const Value.absent(),
    this.nextAction = const Value.absent(),
    this.archived = const Value.absent(),
    this.missionStatementId = const Value.absent(),
    this.focusAreaId = const Value.absent(),
    this.sourceAppointmentRef = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String title,
    this.description = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.location = const Value.absent(),
    required String priority,
    required String status,
    this.quadrant = const Value.absent(),
    this.nextAction = const Value.absent(),
    this.archived = const Value.absent(),
    this.missionStatementId = const Value.absent(),
    this.focusAreaId = const Value.absent(),
    this.sourceAppointmentRef = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       title = Value(title),
       priority = Value(priority),
       status = Value(status);
  static Insertable<TaskRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? dueDate,
    Expression<String>? location,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<String>? quadrant,
    Expression<bool>? nextAction,
    Expression<bool>? archived,
    Expression<String>? missionStatementId,
    Expression<String>? focusAreaId,
    Expression<String>? sourceAppointmentRef,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (dueDate != null) 'due_date': dueDate,
      if (location != null) 'location': location,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (quadrant != null) 'quadrant': quadrant,
      if (nextAction != null) 'next_action': nextAction,
      if (archived != null) 'archived': archived,
      if (missionStatementId != null)
        'mission_statement_id': missionStatementId,
      if (focusAreaId != null) 'focus_area_id': focusAreaId,
      if (sourceAppointmentRef != null)
        'source_appointment_ref': sourceAppointmentRef,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? title,
    Value<String>? description,
    Value<DateTime?>? dueDate,
    Value<String?>? location,
    Value<String>? priority,
    Value<String>? status,
    Value<String?>? quadrant,
    Value<bool>? nextAction,
    Value<bool>? archived,
    Value<String?>? missionStatementId,
    Value<String?>? focusAreaId,
    Value<String?>? sourceAppointmentRef,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      quadrant: quadrant ?? this.quadrant,
      nextAction: nextAction ?? this.nextAction,
      archived: archived ?? this.archived,
      missionStatementId: missionStatementId ?? this.missionStatementId,
      focusAreaId: focusAreaId ?? this.focusAreaId,
      sourceAppointmentRef: sourceAppointmentRef ?? this.sourceAppointmentRef,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $TasksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $TasksTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (quadrant.present) {
      map['quadrant'] = Variable<String>(quadrant.value);
    }
    if (nextAction.present) {
      map['next_action'] = Variable<bool>(nextAction.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (missionStatementId.present) {
      map['mission_statement_id'] = Variable<String>(missionStatementId.value);
    }
    if (focusAreaId.present) {
      map['focus_area_id'] = Variable<String>(focusAreaId.value);
    }
    if (sourceAppointmentRef.present) {
      map['source_appointment_ref'] = Variable<String>(
        sourceAppointmentRef.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('dueDate: $dueDate, ')
          ..write('location: $location, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('quadrant: $quadrant, ')
          ..write('nextAction: $nextAction, ')
          ..write('archived: $archived, ')
          ..write('missionStatementId: $missionStatementId, ')
          ..write('focusAreaId: $focusAreaId, ')
          ..write('sourceAppointmentRef: $sourceAppointmentRef, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubtasksTable extends Subtasks
    with TableInfo<$SubtasksTable, SubtaskRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubtasksTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SubtasksTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    title,
    status,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subtask';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubtaskRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubtaskRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubtaskRecord(
      updatedAt: $SubtasksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SubtasksTable createAlias(String alias) {
    return $SubtasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class SubtaskRecord extends DataClass
    implements Insertable<SubtaskRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String taskId;
  final String title;
  final String status;
  final int position;
  const SubtaskRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.taskId,
    required this.title,
    required this.status,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $SubtasksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['task_id'] = Variable<String>(taskId);
    map['title'] = Variable<String>(title);
    map['status'] = Variable<String>(status);
    map['position'] = Variable<int>(position);
    return map;
  }

  SubtasksCompanion toCompanion(bool nullToAbsent) {
    return SubtasksCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      taskId: Value(taskId),
      title: Value(title),
      status: Value(status),
      position: Value(position),
    );
  }

  factory SubtaskRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubtaskRecord(
      updatedAt: $SubtasksTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      taskId: serializer.fromJson<String>(json['task_id']),
      title: serializer.fromJson<String>(json['title']),
      status: serializer.fromJson<String>(json['status']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $SubtasksTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'task_id': serializer.toJson<String>(taskId),
      'title': serializer.toJson<String>(title),
      'status': serializer.toJson<String>(status),
      'position': serializer.toJson<int>(position),
    };
  }

  SubtaskRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? taskId,
    String? title,
    String? status,
    int? position,
  }) => SubtaskRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    taskId: taskId ?? this.taskId,
    title: title ?? this.title,
    status: status ?? this.status,
    position: position ?? this.position,
  );
  SubtaskRecord copyWithCompanion(SubtasksCompanion data) {
    return SubtaskRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      title: data.title.present ? data.title.value : this.title,
      status: data.status.present ? data.status.value : this.status,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubtaskRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    title,
    status,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubtaskRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.taskId == this.taskId &&
          other.title == this.title &&
          other.status == this.status &&
          other.position == this.position);
}

class SubtasksCompanion extends UpdateCompanion<SubtaskRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> taskId;
  final Value<String> title;
  final Value<String> status;
  final Value<int> position;
  final Value<int> rowid;
  const SubtasksCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.title = const Value.absent(),
    this.status = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubtasksCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String taskId,
    required String title,
    required String status,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       taskId = Value(taskId),
       title = Value(title),
       status = Value(status);
  static Insertable<SubtaskRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? taskId,
    Expression<String>? title,
    Expression<String>? status,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (taskId != null) 'task_id': taskId,
      if (title != null) 'title': title,
      if (status != null) 'status': status,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubtasksCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? taskId,
    Value<String>? title,
    Value<String>? status,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SubtasksCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      status: status ?? this.status,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $SubtasksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubtasksCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecklistItemsTable extends ChecklistItems
    with TableInfo<$ChecklistItemsTable, ChecklistItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistItemsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChecklistItemsTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    content,
    done,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChecklistItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistItemRecord(
      updatedAt: $ChecklistItemsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ChecklistItemsTable createAlias(String alias) {
    return $ChecklistItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class ChecklistItemRecord extends DataClass
    implements Insertable<ChecklistItemRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String taskId;
  final String content;
  final bool done;
  final int position;
  const ChecklistItemRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.taskId,
    required this.content,
    required this.done,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $ChecklistItemsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['task_id'] = Variable<String>(taskId);
    map['text'] = Variable<String>(content);
    map['done'] = Variable<bool>(done);
    map['position'] = Variable<int>(position);
    return map;
  }

  ChecklistItemsCompanion toCompanion(bool nullToAbsent) {
    return ChecklistItemsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      taskId: Value(taskId),
      content: Value(content),
      done: Value(done),
      position: Value(position),
    );
  }

  factory ChecklistItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistItemRecord(
      updatedAt: $ChecklistItemsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      taskId: serializer.fromJson<String>(json['task_id']),
      content: serializer.fromJson<String>(json['text']),
      done: serializer.fromJson<bool>(json['done']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $ChecklistItemsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'task_id': serializer.toJson<String>(taskId),
      'text': serializer.toJson<String>(content),
      'done': serializer.toJson<bool>(done),
      'position': serializer.toJson<int>(position),
    };
  }

  ChecklistItemRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? taskId,
    String? content,
    bool? done,
    int? position,
  }) => ChecklistItemRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    taskId: taskId ?? this.taskId,
    content: content ?? this.content,
    done: done ?? this.done,
    position: position ?? this.position,
  );
  ChecklistItemRecord copyWithCompanion(ChecklistItemsCompanion data) {
    return ChecklistItemRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      content: data.content.present ? data.content.value : this.content,
      done: data.done.present ? data.done.value : this.done,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItemRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('content: $content, ')
          ..write('done: $done, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    content,
    done,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistItemRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.taskId == this.taskId &&
          other.content == this.content &&
          other.done == this.done &&
          other.position == this.position);
}

class ChecklistItemsCompanion extends UpdateCompanion<ChecklistItemRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> taskId;
  final Value<String> content;
  final Value<bool> done;
  final Value<int> position;
  final Value<int> rowid;
  const ChecklistItemsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.content = const Value.absent(),
    this.done = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecklistItemsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String taskId,
    required String content,
    this.done = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       taskId = Value(taskId),
       content = Value(content);
  static Insertable<ChecklistItemRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? taskId,
    Expression<String>? content,
    Expression<bool>? done,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (taskId != null) 'task_id': taskId,
      if (content != null) 'text': content,
      if (done != null) 'done': done,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecklistItemsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? taskId,
    Value<String>? content,
    Value<bool>? done,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ChecklistItemsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      content: content ?? this.content,
      done: done ?? this.done,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ChecklistItemsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItemsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('content: $content, ')
          ..write('done: $done, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContextsTable extends Contexts
    with TableInfo<$ContextsTable, ContextRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContextsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ContextsTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'context';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContextRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContextRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContextRecord(
      updatedAt: $ContextsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ContextsTable createAlias(String alias) {
    return $ContextsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class ContextRecord extends DataClass
    implements Insertable<ContextRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String name;
  const ContextRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $ContextsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['name'] = Variable<String>(name);
    return map;
  }

  ContextsCompanion toCompanion(bool nullToAbsent) {
    return ContextsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      name: Value(name),
    );
  }

  factory ContextRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContextRecord(
      updatedAt: $ContextsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $ContextsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'name': serializer.toJson<String>(name),
    };
  }

  ContextRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? name,
  }) => ContextRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    name: name ?? this.name,
  );
  ContextRecord copyWithCompanion(ContextsCompanion data) {
    return ContextRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContextRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, version, deleted, id, ownerId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContextRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.name == this.name);
}

class ContextsCompanion extends UpdateCompanion<ContextRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> name;
  final Value<int> rowid;
  const ContextsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContextsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String name,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       name = Value(name);
  static Insertable<ContextRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContextsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return ContextsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ContextsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContextsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskContextsTable extends TaskContexts
    with TableInfo<$TaskContextsTable, TaskContextRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskContextsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TaskContextsTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contextIdMeta = const VerificationMeta(
    'contextId',
  );
  @override
  late final GeneratedColumn<String> contextId = GeneratedColumn<String>(
    'context_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES context (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    taskId,
    contextId,
    ownerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_context';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskContextRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('context_id')) {
      context.handle(
        _contextIdMeta,
        contextId.isAcceptableOrUnknown(data['context_id']!, _contextIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contextIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, contextId};
  @override
  TaskContextRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskContextRecord(
      updatedAt: $TaskContextsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      contextId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
    );
  }

  @override
  $TaskContextsTable createAlias(String alias) {
    return $TaskContextsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class TaskContextRecord extends DataClass
    implements Insertable<TaskContextRecord> {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String taskId;
  final String contextId;
  final String ownerId;
  const TaskContextRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.taskId,
    required this.contextId,
    required this.ownerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $TaskContextsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['task_id'] = Variable<String>(taskId);
    map['context_id'] = Variable<String>(contextId);
    map['owner_id'] = Variable<String>(ownerId);
    return map;
  }

  TaskContextsCompanion toCompanion(bool nullToAbsent) {
    return TaskContextsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      taskId: Value(taskId),
      contextId: Value(contextId),
      ownerId: Value(ownerId),
    );
  }

  factory TaskContextRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskContextRecord(
      updatedAt: $TaskContextsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      taskId: serializer.fromJson<String>(json['task_id']),
      contextId: serializer.fromJson<String>(json['context_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $TaskContextsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'task_id': serializer.toJson<String>(taskId),
      'context_id': serializer.toJson<String>(contextId),
      'owner_id': serializer.toJson<String>(ownerId),
    };
  }

  TaskContextRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? taskId,
    String? contextId,
    String? ownerId,
  }) => TaskContextRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    taskId: taskId ?? this.taskId,
    contextId: contextId ?? this.contextId,
    ownerId: ownerId ?? this.ownerId,
  );
  TaskContextRecord copyWithCompanion(TaskContextsCompanion data) {
    return TaskContextRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      contextId: data.contextId.present ? data.contextId.value : this.contextId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskContextRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('taskId: $taskId, ')
          ..write('contextId: $contextId, ')
          ..write('ownerId: $ownerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, version, deleted, taskId, contextId, ownerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskContextRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.taskId == this.taskId &&
          other.contextId == this.contextId &&
          other.ownerId == this.ownerId);
}

class TaskContextsCompanion extends UpdateCompanion<TaskContextRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> taskId;
  final Value<String> contextId;
  final Value<String> ownerId;
  final Value<int> rowid;
  const TaskContextsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.taskId = const Value.absent(),
    this.contextId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskContextsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String taskId,
    required String contextId,
    required String ownerId,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       taskId = Value(taskId),
       contextId = Value(contextId),
       ownerId = Value(ownerId);
  static Insertable<TaskContextRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? taskId,
    Expression<String>? contextId,
    Expression<String>? ownerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (taskId != null) 'task_id': taskId,
      if (contextId != null) 'context_id': contextId,
      if (ownerId != null) 'owner_id': ownerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskContextsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? taskId,
    Value<String>? contextId,
    Value<String>? ownerId,
    Value<int>? rowid,
  }) {
    return TaskContextsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      taskId: taskId ?? this.taskId,
      contextId: contextId ?? this.contextId,
      ownerId: ownerId ?? this.ownerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $TaskContextsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (contextId.present) {
      map['context_id'] = Variable<String>(contextId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskContextsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('taskId: $taskId, ')
          ..write('contextId: $contextId, ')
          ..write('ownerId: $ownerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxItemsTable extends InboxItems
    with TableInfo<$InboxItemsTable, InboxItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxItemsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InboxItemsTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> capturedOn =
      GeneratedColumn<String>(
        'captured_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($InboxItemsTable.$convertercapturedOn);
  static const VerificationMeta _processedMeta = const VerificationMeta(
    'processed',
  );
  @override
  late final GeneratedColumn<bool> processed = GeneratedColumn<bool>(
    'processed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("processed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    content,
    capturedOn,
    processed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('processed')) {
      context.handle(
        _processedMeta,
        processed.isAcceptableOrUnknown(data['processed']!, _processedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InboxItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxItemRecord(
      updatedAt: $InboxItemsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      capturedOn: $InboxItemsTable.$convertercapturedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}captured_on'],
        )!,
      ),
      processed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}processed'],
      )!,
    );
  }

  @override
  $InboxItemsTable createAlias(String alias) {
    return $InboxItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $convertercapturedOn =
      const UtcDateTimeConverter();
}

class InboxItemRecord extends DataClass
    implements Insertable<InboxItemRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String content;
  final DateTime capturedOn;
  final bool processed;
  const InboxItemRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.content,
    required this.capturedOn,
    required this.processed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $InboxItemsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['text'] = Variable<String>(content);
    {
      map['captured_on'] = Variable<String>(
        $InboxItemsTable.$convertercapturedOn.toSql(capturedOn),
      );
    }
    map['processed'] = Variable<bool>(processed);
    return map;
  }

  InboxItemsCompanion toCompanion(bool nullToAbsent) {
    return InboxItemsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      content: Value(content),
      capturedOn: Value(capturedOn),
      processed: Value(processed),
    );
  }

  factory InboxItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxItemRecord(
      updatedAt: $InboxItemsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      content: serializer.fromJson<String>(json['text']),
      capturedOn: $InboxItemsTable.$convertercapturedOn.fromJson(
        serializer.fromJson<String>(json['captured_on']),
      ),
      processed: serializer.fromJson<bool>(json['processed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $InboxItemsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'text': serializer.toJson<String>(content),
      'captured_on': serializer.toJson<String>(
        $InboxItemsTable.$convertercapturedOn.toJson(capturedOn),
      ),
      'processed': serializer.toJson<bool>(processed),
    };
  }

  InboxItemRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? content,
    DateTime? capturedOn,
    bool? processed,
  }) => InboxItemRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    content: content ?? this.content,
    capturedOn: capturedOn ?? this.capturedOn,
    processed: processed ?? this.processed,
  );
  InboxItemRecord copyWithCompanion(InboxItemsCompanion data) {
    return InboxItemRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      content: data.content.present ? data.content.value : this.content,
      capturedOn: data.capturedOn.present
          ? data.capturedOn.value
          : this.capturedOn,
      processed: data.processed.present ? data.processed.value : this.processed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxItemRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('content: $content, ')
          ..write('capturedOn: $capturedOn, ')
          ..write('processed: $processed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    content,
    capturedOn,
    processed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxItemRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.content == this.content &&
          other.capturedOn == this.capturedOn &&
          other.processed == this.processed);
}

class InboxItemsCompanion extends UpdateCompanion<InboxItemRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> content;
  final Value<DateTime> capturedOn;
  final Value<bool> processed;
  final Value<int> rowid;
  const InboxItemsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.content = const Value.absent(),
    this.capturedOn = const Value.absent(),
    this.processed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxItemsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String content,
    required DateTime capturedOn,
    this.processed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       content = Value(content),
       capturedOn = Value(capturedOn);
  static Insertable<InboxItemRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? content,
    Expression<String>? capturedOn,
    Expression<bool>? processed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (content != null) 'text': content,
      if (capturedOn != null) 'captured_on': capturedOn,
      if (processed != null) 'processed': processed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxItemsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? content,
    Value<DateTime>? capturedOn,
    Value<bool>? processed,
    Value<int>? rowid,
  }) {
    return InboxItemsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      content: content ?? this.content,
      capturedOn: capturedOn ?? this.capturedOn,
      processed: processed ?? this.processed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $InboxItemsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (capturedOn.present) {
      map['captured_on'] = Variable<String>(
        $InboxItemsTable.$convertercapturedOn.toSql(capturedOn.value),
      );
    }
    if (processed.present) {
      map['processed'] = Variable<bool>(processed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxItemsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('content: $content, ')
          ..write('capturedOn: $capturedOn, ')
          ..write('processed: $processed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeadlineRepresentationsTable extends DeadlineRepresentations
    with
        TableInfo<$DeadlineRepresentationsTable, DeadlineRepresentationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeadlineRepresentationsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $DeadlineRepresentationsTable.$converterupdatedAt,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> dueDateTime =
      GeneratedColumn<String>(
        'due_date_time',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $DeadlineRepresentationsTable.$converterdueDateTime,
      );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String>
  lastSynchronized =
      GeneratedColumn<String>(
        'last_synchronized',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $DeadlineRepresentationsTable.$converterlastSynchronized,
      );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    dueDateTime,
    externalId,
    lastSynchronized,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deadline_representation';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeadlineRepresentationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_externalIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {taskId},
  ];
  @override
  DeadlineRepresentationRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeadlineRepresentationRecord(
      updatedAt: $DeadlineRepresentationsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      dueDateTime: $DeadlineRepresentationsTable.$converterdueDateTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date_time'],
        )!,
      ),
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      )!,
      lastSynchronized: $DeadlineRepresentationsTable.$converterlastSynchronized
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}last_synchronized'],
            )!,
          ),
    );
  }

  @override
  $DeadlineRepresentationsTable createAlias(String alias) {
    return $DeadlineRepresentationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterdueDateTime =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String>
  $converterlastSynchronized = const UtcDateTimeConverter();
}

class DeadlineRepresentationRecord extends DataClass
    implements Insertable<DeadlineRepresentationRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String taskId;
  final DateTime dueDateTime;
  final String externalId;
  final DateTime lastSynchronized;
  const DeadlineRepresentationRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.taskId,
    required this.dueDateTime,
    required this.externalId,
    required this.lastSynchronized,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $DeadlineRepresentationsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['task_id'] = Variable<String>(taskId);
    {
      map['due_date_time'] = Variable<String>(
        $DeadlineRepresentationsTable.$converterdueDateTime.toSql(dueDateTime),
      );
    }
    map['external_id'] = Variable<String>(externalId);
    {
      map['last_synchronized'] = Variable<String>(
        $DeadlineRepresentationsTable.$converterlastSynchronized.toSql(
          lastSynchronized,
        ),
      );
    }
    return map;
  }

  DeadlineRepresentationsCompanion toCompanion(bool nullToAbsent) {
    return DeadlineRepresentationsCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      taskId: Value(taskId),
      dueDateTime: Value(dueDateTime),
      externalId: Value(externalId),
      lastSynchronized: Value(lastSynchronized),
    );
  }

  factory DeadlineRepresentationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeadlineRepresentationRecord(
      updatedAt: $DeadlineRepresentationsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      taskId: serializer.fromJson<String>(json['task_id']),
      dueDateTime: $DeadlineRepresentationsTable.$converterdueDateTime.fromJson(
        serializer.fromJson<String>(json['due_date_time']),
      ),
      externalId: serializer.fromJson<String>(json['external_id']),
      lastSynchronized: $DeadlineRepresentationsTable.$converterlastSynchronized
          .fromJson(serializer.fromJson<String>(json['last_synchronized'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $DeadlineRepresentationsTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'task_id': serializer.toJson<String>(taskId),
      'due_date_time': serializer.toJson<String>(
        $DeadlineRepresentationsTable.$converterdueDateTime.toJson(dueDateTime),
      ),
      'external_id': serializer.toJson<String>(externalId),
      'last_synchronized': serializer.toJson<String>(
        $DeadlineRepresentationsTable.$converterlastSynchronized.toJson(
          lastSynchronized,
        ),
      ),
    };
  }

  DeadlineRepresentationRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? taskId,
    DateTime? dueDateTime,
    String? externalId,
    DateTime? lastSynchronized,
  }) => DeadlineRepresentationRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    taskId: taskId ?? this.taskId,
    dueDateTime: dueDateTime ?? this.dueDateTime,
    externalId: externalId ?? this.externalId,
    lastSynchronized: lastSynchronized ?? this.lastSynchronized,
  );
  DeadlineRepresentationRecord copyWithCompanion(
    DeadlineRepresentationsCompanion data,
  ) {
    return DeadlineRepresentationRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      dueDateTime: data.dueDateTime.present
          ? data.dueDateTime.value
          : this.dueDateTime,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      lastSynchronized: data.lastSynchronized.present
          ? data.lastSynchronized.value
          : this.lastSynchronized,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeadlineRepresentationRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('dueDateTime: $dueDateTime, ')
          ..write('externalId: $externalId, ')
          ..write('lastSynchronized: $lastSynchronized')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    dueDateTime,
    externalId,
    lastSynchronized,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeadlineRepresentationRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.taskId == this.taskId &&
          other.dueDateTime == this.dueDateTime &&
          other.externalId == this.externalId &&
          other.lastSynchronized == this.lastSynchronized);
}

class DeadlineRepresentationsCompanion
    extends UpdateCompanion<DeadlineRepresentationRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> taskId;
  final Value<DateTime> dueDateTime;
  final Value<String> externalId;
  final Value<DateTime> lastSynchronized;
  final Value<int> rowid;
  const DeadlineRepresentationsCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.dueDateTime = const Value.absent(),
    this.externalId = const Value.absent(),
    this.lastSynchronized = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeadlineRepresentationsCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String taskId,
    required DateTime dueDateTime,
    required String externalId,
    required DateTime lastSynchronized,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       taskId = Value(taskId),
       dueDateTime = Value(dueDateTime),
       externalId = Value(externalId),
       lastSynchronized = Value(lastSynchronized);
  static Insertable<DeadlineRepresentationRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? taskId,
    Expression<String>? dueDateTime,
    Expression<String>? externalId,
    Expression<String>? lastSynchronized,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (taskId != null) 'task_id': taskId,
      if (dueDateTime != null) 'due_date_time': dueDateTime,
      if (externalId != null) 'external_id': externalId,
      if (lastSynchronized != null) 'last_synchronized': lastSynchronized,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeadlineRepresentationsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? taskId,
    Value<DateTime>? dueDateTime,
    Value<String>? externalId,
    Value<DateTime>? lastSynchronized,
    Value<int>? rowid,
  }) {
    return DeadlineRepresentationsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      dueDateTime: dueDateTime ?? this.dueDateTime,
      externalId: externalId ?? this.externalId,
      lastSynchronized: lastSynchronized ?? this.lastSynchronized,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $DeadlineRepresentationsTable.$converterupdatedAt.toSql(
          updatedAt.value,
        ),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (dueDateTime.present) {
      map['due_date_time'] = Variable<String>(
        $DeadlineRepresentationsTable.$converterdueDateTime.toSql(
          dueDateTime.value,
        ),
      );
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (lastSynchronized.present) {
      map['last_synchronized'] = Variable<String>(
        $DeadlineRepresentationsTable.$converterlastSynchronized.toSql(
          lastSynchronized.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeadlineRepresentationsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('dueDateTime: $dueDateTime, ')
          ..write('externalId: $externalId, ')
          ..write('lastSynchronized: $lastSynchronized, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimeSpentEntriesTable extends TimeSpentEntries
    with TableInfo<$TimeSpentEntriesTable, TimeSpentEntryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeSpentEntriesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TimeSpentEntriesTable.$converterupdatedAt);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_account (id)',
    ),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TimeSpentEntriesTable.$converterdate);
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    date,
    durationMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'time_spent_entry';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeSpentEntryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimeSpentEntryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeSpentEntryRecord(
      updatedAt: $TimeSpentEntriesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      date: $TimeSpentEntriesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
    );
  }

  @override
  $TimeSpentEntriesTable createAlias(String alias) {
    return $TimeSpentEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterdate =
      const DateConverter();
}

class TimeSpentEntryRecord extends DataClass
    implements Insertable<TimeSpentEntryRecord>, SyncedRecord {
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final String id;
  final String ownerId;
  final String taskId;
  final DateTime date;
  final int durationMinutes;
  const TimeSpentEntryRecord({
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.id,
    required this.ownerId,
    required this.taskId,
    required this.date,
    required this.durationMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['updated_at'] = Variable<String>(
        $TimeSpentEntriesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['task_id'] = Variable<String>(taskId);
    {
      map['date'] = Variable<String>(
        $TimeSpentEntriesTable.$converterdate.toSql(date),
      );
    }
    map['duration_minutes'] = Variable<int>(durationMinutes);
    return map;
  }

  TimeSpentEntriesCompanion toCompanion(bool nullToAbsent) {
    return TimeSpentEntriesCompanion(
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      id: Value(id),
      ownerId: Value(ownerId),
      taskId: Value(taskId),
      date: Value(date),
      durationMinutes: Value(durationMinutes),
    );
  }

  factory TimeSpentEntryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeSpentEntryRecord(
      updatedAt: $TimeSpentEntriesTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      taskId: serializer.fromJson<String>(json['task_id']),
      date: $TimeSpentEntriesTable.$converterdate.fromJson(
        serializer.fromJson<String>(json['date']),
      ),
      durationMinutes: serializer.fromJson<int>(json['duration_minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updated_at': serializer.toJson<String>(
        $TimeSpentEntriesTable.$converterupdatedAt.toJson(updatedAt),
      ),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'task_id': serializer.toJson<String>(taskId),
      'date': serializer.toJson<String>(
        $TimeSpentEntriesTable.$converterdate.toJson(date),
      ),
      'duration_minutes': serializer.toJson<int>(durationMinutes),
    };
  }

  TimeSpentEntryRecord copyWith({
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    String? id,
    String? ownerId,
    String? taskId,
    DateTime? date,
    int? durationMinutes,
  }) => TimeSpentEntryRecord(
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    taskId: taskId ?? this.taskId,
    date: date ?? this.date,
    durationMinutes: durationMinutes ?? this.durationMinutes,
  );
  TimeSpentEntryRecord copyWithCompanion(TimeSpentEntriesCompanion data) {
    return TimeSpentEntryRecord(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      date: data.date.present ? data.date.value : this.date,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeSpentEntryRecord(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('date: $date, ')
          ..write('durationMinutes: $durationMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    version,
    deleted,
    id,
    ownerId,
    taskId,
    date,
    durationMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeSpentEntryRecord &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.taskId == this.taskId &&
          other.date == this.date &&
          other.durationMinutes == this.durationMinutes);
}

class TimeSpentEntriesCompanion extends UpdateCompanion<TimeSpentEntryRecord> {
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> taskId;
  final Value<DateTime> date;
  final Value<int> durationMinutes;
  final Value<int> rowid;
  const TimeSpentEntriesCompanion({
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.date = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimeSpentEntriesCompanion.insert({
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    required String id,
    required String ownerId,
    required String taskId,
    required DateTime date,
    required int durationMinutes,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       id = Value(id),
       ownerId = Value(ownerId),
       taskId = Value(taskId),
       date = Value(date),
       durationMinutes = Value(durationMinutes);
  static Insertable<TimeSpentEntryRecord> custom({
    Expression<String>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? taskId,
    Expression<String>? date,
    Expression<int>? durationMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (taskId != null) 'task_id': taskId,
      if (date != null) 'date': date,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimeSpentEntriesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? taskId,
    Value<DateTime>? date,
    Value<int>? durationMinutes,
    Value<int>? rowid,
  }) {
    return TimeSpentEntriesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      date: date ?? this.date,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $TimeSpentEntriesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $TimeSpentEntriesTable.$converterdate.toSql(date.value),
      );
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeSpentEntriesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('taskId: $taskId, ')
          ..write('date: $date, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppointmentsTable extends Appointments
    with TableInfo<$AppointmentsTable, AppointmentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> start =
      GeneratedColumn<String>(
        'start',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AppointmentsTable.$converterstart);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> end =
      GeneratedColumn<String>(
        'end',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AppointmentsTable.$converterend);
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingChangeMeta = const VerificationMeta(
    'pendingChange',
  );
  @override
  late final GeneratedColumn<bool> pendingChange = GeneratedColumn<bool>(
    'pending_change',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_change" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AppointmentsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    externalId,
    calendarId,
    title,
    start,
    end,
    location,
    notes,
    pendingChange,
    deleted,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appointment';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppointmentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('pending_change')) {
      context.handle(
        _pendingChangeMeta,
        pendingChange.isAcceptableOrUnknown(
          data['pending_change']!,
          _pendingChangeMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppointmentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppointmentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      ),
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      start: $AppointmentsTable.$converterstart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start'],
        )!,
      ),
      end: $AppointmentsTable.$converterend.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end'],
        )!,
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      pendingChange: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_change'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      updatedAt: $AppointmentsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $AppointmentsTable createAlias(String alias) {
    return $AppointmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterstart =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterend =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime, String, String> $converterupdatedAt =
      const UtcDateTimeConverter();
}

class AppointmentRecord extends DataClass
    implements Insertable<AppointmentRecord> {
  final String id;
  final String ownerId;
  final String? externalId;
  final String? calendarId;
  final String title;
  final DateTime start;
  final DateTime end;
  final String? location;
  final String? notes;
  final bool pendingChange;
  final bool deleted;
  final DateTime updatedAt;
  const AppointmentRecord({
    required this.id,
    required this.ownerId,
    this.externalId,
    this.calendarId,
    required this.title,
    required this.start,
    required this.end,
    this.location,
    this.notes,
    required this.pendingChange,
    required this.deleted,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || calendarId != null) {
      map['calendar_id'] = Variable<String>(calendarId);
    }
    map['title'] = Variable<String>(title);
    {
      map['start'] = Variable<String>(
        $AppointmentsTable.$converterstart.toSql(start),
      );
    }
    {
      map['end'] = Variable<String>(
        $AppointmentsTable.$converterend.toSql(end),
      );
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['pending_change'] = Variable<bool>(pendingChange);
    map['deleted'] = Variable<bool>(deleted);
    {
      map['updated_at'] = Variable<String>(
        $AppointmentsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  AppointmentsCompanion toCompanion(bool nullToAbsent) {
    return AppointmentsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      calendarId: calendarId == null && nullToAbsent
          ? const Value.absent()
          : Value(calendarId),
      title: Value(title),
      start: Value(start),
      end: Value(end),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      pendingChange: Value(pendingChange),
      deleted: Value(deleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppointmentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppointmentRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      externalId: serializer.fromJson<String?>(json['external_id']),
      calendarId: serializer.fromJson<String?>(json['calendar_id']),
      title: serializer.fromJson<String>(json['title']),
      start: $AppointmentsTable.$converterstart.fromJson(
        serializer.fromJson<String>(json['start']),
      ),
      end: $AppointmentsTable.$converterend.fromJson(
        serializer.fromJson<String>(json['end']),
      ),
      location: serializer.fromJson<String?>(json['location']),
      notes: serializer.fromJson<String?>(json['notes']),
      pendingChange: serializer.fromJson<bool>(json['pending_change']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedAt: $AppointmentsTable.$converterupdatedAt.fromJson(
        serializer.fromJson<String>(json['updated_at']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'external_id': serializer.toJson<String?>(externalId),
      'calendar_id': serializer.toJson<String?>(calendarId),
      'title': serializer.toJson<String>(title),
      'start': serializer.toJson<String>(
        $AppointmentsTable.$converterstart.toJson(start),
      ),
      'end': serializer.toJson<String>(
        $AppointmentsTable.$converterend.toJson(end),
      ),
      'location': serializer.toJson<String?>(location),
      'notes': serializer.toJson<String?>(notes),
      'pending_change': serializer.toJson<bool>(pendingChange),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_at': serializer.toJson<String>(
        $AppointmentsTable.$converterupdatedAt.toJson(updatedAt),
      ),
    };
  }

  AppointmentRecord copyWith({
    String? id,
    String? ownerId,
    Value<String?> externalId = const Value.absent(),
    Value<String?> calendarId = const Value.absent(),
    String? title,
    DateTime? start,
    DateTime? end,
    Value<String?> location = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? pendingChange,
    bool? deleted,
    DateTime? updatedAt,
  }) => AppointmentRecord(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    externalId: externalId.present ? externalId.value : this.externalId,
    calendarId: calendarId.present ? calendarId.value : this.calendarId,
    title: title ?? this.title,
    start: start ?? this.start,
    end: end ?? this.end,
    location: location.present ? location.value : this.location,
    notes: notes.present ? notes.value : this.notes,
    pendingChange: pendingChange ?? this.pendingChange,
    deleted: deleted ?? this.deleted,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppointmentRecord copyWithCompanion(AppointmentsCompanion data) {
    return AppointmentRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      title: data.title.present ? data.title.value : this.title,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      location: data.location.present ? data.location.value : this.location,
      notes: data.notes.present ? data.notes.value : this.notes,
      pendingChange: data.pendingChange.present
          ? data.pendingChange.value
          : this.pendingChange,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentRecord(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('externalId: $externalId, ')
          ..write('calendarId: $calendarId, ')
          ..write('title: $title, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('pendingChange: $pendingChange, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    externalId,
    calendarId,
    title,
    start,
    end,
    location,
    notes,
    pendingChange,
    deleted,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppointmentRecord &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.externalId == this.externalId &&
          other.calendarId == this.calendarId &&
          other.title == this.title &&
          other.start == this.start &&
          other.end == this.end &&
          other.location == this.location &&
          other.notes == this.notes &&
          other.pendingChange == this.pendingChange &&
          other.deleted == this.deleted &&
          other.updatedAt == this.updatedAt);
}

class AppointmentsCompanion extends UpdateCompanion<AppointmentRecord> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String?> externalId;
  final Value<String?> calendarId;
  final Value<String> title;
  final Value<DateTime> start;
  final Value<DateTime> end;
  final Value<String?> location;
  final Value<String?> notes;
  final Value<bool> pendingChange;
  final Value<bool> deleted;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppointmentsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.externalId = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.title = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.pendingChange = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppointmentsCompanion.insert({
    required String id,
    required String ownerId,
    this.externalId = const Value.absent(),
    this.calendarId = const Value.absent(),
    required String title,
    required DateTime start,
    required DateTime end,
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.pendingChange = const Value.absent(),
    this.deleted = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       title = Value(title),
       start = Value(start),
       end = Value(end),
       updatedAt = Value(updatedAt);
  static Insertable<AppointmentRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? externalId,
    Expression<String>? calendarId,
    Expression<String>? title,
    Expression<String>? start,
    Expression<String>? end,
    Expression<String>? location,
    Expression<String>? notes,
    Expression<bool>? pendingChange,
    Expression<bool>? deleted,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (externalId != null) 'external_id': externalId,
      if (calendarId != null) 'calendar_id': calendarId,
      if (title != null) 'title': title,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
      if (pendingChange != null) 'pending_change': pendingChange,
      if (deleted != null) 'deleted': deleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppointmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String?>? externalId,
    Value<String?>? calendarId,
    Value<String>? title,
    Value<DateTime>? start,
    Value<DateTime>? end,
    Value<String?>? location,
    Value<String?>? notes,
    Value<bool>? pendingChange,
    Value<bool>? deleted,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppointmentsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      externalId: externalId ?? this.externalId,
      calendarId: calendarId ?? this.calendarId,
      title: title ?? this.title,
      start: start ?? this.start,
      end: end ?? this.end,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      pendingChange: pendingChange ?? this.pendingChange,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (start.present) {
      map['start'] = Variable<String>(
        $AppointmentsTable.$converterstart.toSql(start.value),
      );
    }
    if (end.present) {
      map['end'] = Variable<String>(
        $AppointmentsTable.$converterend.toSql(end.value),
      );
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (pendingChange.present) {
      map['pending_change'] = Variable<bool>(pendingChange.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $AppointmentsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('externalId: $externalId, ')
          ..write('calendarId: $calendarId, ')
          ..write('title: $title, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('pendingChange: $pendingChange, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChangeLogRowsTable extends ChangeLogRows
    with TableInfo<$ChangeLogRowsTable, ChangeLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangeLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _changedTableMeta = const VerificationMeta(
    'changedTable',
  );
  @override
  late final GeneratedColumn<String> changedTable = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChangeLogRowsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    changeId,
    changedTable,
    recordId,
    operation,
    payload,
    baseVersion,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'change_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChangeLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _changedTableMeta,
        changedTable.isAcceptableOrUnknown(
          data['table_name']!,
          _changedTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedTableMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  ChangeLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeLogRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      changedTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      )!,
      createdAt: $ChangeLogRowsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $ChangeLogRowsTable createAlias(String alias) {
    return $ChangeLogRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $convertercreatedAt =
      const UtcDateTimeConverter();
}

class ChangeLogRow extends DataClass implements Insertable<ChangeLogRow> {
  final int seq;
  final String changeId;
  final String changedTable;
  final String recordId;
  final String operation;
  final String payload;
  final int baseVersion;
  final DateTime createdAt;
  const ChangeLogRow({
    required this.seq,
    required this.changeId,
    required this.changedTable,
    required this.recordId,
    required this.operation,
    required this.payload,
    required this.baseVersion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['change_id'] = Variable<String>(changeId);
    map['table_name'] = Variable<String>(changedTable);
    map['record_id'] = Variable<String>(recordId);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['base_version'] = Variable<int>(baseVersion);
    {
      map['created_at'] = Variable<String>(
        $ChangeLogRowsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  ChangeLogRowsCompanion toCompanion(bool nullToAbsent) {
    return ChangeLogRowsCompanion(
      seq: Value(seq),
      changeId: Value(changeId),
      changedTable: Value(changedTable),
      recordId: Value(recordId),
      operation: Value(operation),
      payload: Value(payload),
      baseVersion: Value(baseVersion),
      createdAt: Value(createdAt),
    );
  }

  factory ChangeLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeLogRow(
      seq: serializer.fromJson<int>(json['seq']),
      changeId: serializer.fromJson<String>(json['change_id']),
      changedTable: serializer.fromJson<String>(json['table_name']),
      recordId: serializer.fromJson<String>(json['record_id']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      baseVersion: serializer.fromJson<int>(json['base_version']),
      createdAt: $ChangeLogRowsTable.$convertercreatedAt.fromJson(
        serializer.fromJson<String>(json['created_at']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'change_id': serializer.toJson<String>(changeId),
      'table_name': serializer.toJson<String>(changedTable),
      'record_id': serializer.toJson<String>(recordId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'base_version': serializer.toJson<int>(baseVersion),
      'created_at': serializer.toJson<String>(
        $ChangeLogRowsTable.$convertercreatedAt.toJson(createdAt),
      ),
    };
  }

  ChangeLogRow copyWith({
    int? seq,
    String? changeId,
    String? changedTable,
    String? recordId,
    String? operation,
    String? payload,
    int? baseVersion,
    DateTime? createdAt,
  }) => ChangeLogRow(
    seq: seq ?? this.seq,
    changeId: changeId ?? this.changeId,
    changedTable: changedTable ?? this.changedTable,
    recordId: recordId ?? this.recordId,
    operation: operation ?? this.operation,
    payload: payload ?? this.payload,
    baseVersion: baseVersion ?? this.baseVersion,
    createdAt: createdAt ?? this.createdAt,
  );
  ChangeLogRow copyWithCompanion(ChangeLogRowsCompanion data) {
    return ChangeLogRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      changedTable: data.changedTable.present
          ? data.changedTable.value
          : this.changedTable,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogRow(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('changedTable: $changedTable, ')
          ..write('recordId: $recordId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    changeId,
    changedTable,
    recordId,
    operation,
    payload,
    baseVersion,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeLogRow &&
          other.seq == this.seq &&
          other.changeId == this.changeId &&
          other.changedTable == this.changedTable &&
          other.recordId == this.recordId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.baseVersion == this.baseVersion &&
          other.createdAt == this.createdAt);
}

class ChangeLogRowsCompanion extends UpdateCompanion<ChangeLogRow> {
  final Value<int> seq;
  final Value<String> changeId;
  final Value<String> changedTable;
  final Value<String> recordId;
  final Value<String> operation;
  final Value<String> payload;
  final Value<int> baseVersion;
  final Value<DateTime> createdAt;
  const ChangeLogRowsCompanion({
    this.seq = const Value.absent(),
    this.changeId = const Value.absent(),
    this.changedTable = const Value.absent(),
    this.recordId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChangeLogRowsCompanion.insert({
    this.seq = const Value.absent(),
    required String changeId,
    required String changedTable,
    required String recordId,
    required String operation,
    required String payload,
    required int baseVersion,
    required DateTime createdAt,
  }) : changeId = Value(changeId),
       changedTable = Value(changedTable),
       recordId = Value(recordId),
       operation = Value(operation),
       payload = Value(payload),
       baseVersion = Value(baseVersion),
       createdAt = Value(createdAt);
  static Insertable<ChangeLogRow> custom({
    Expression<int>? seq,
    Expression<String>? changeId,
    Expression<String>? changedTable,
    Expression<String>? recordId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<int>? baseVersion,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (changeId != null) 'change_id': changeId,
      if (changedTable != null) 'table_name': changedTable,
      if (recordId != null) 'record_id': recordId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (baseVersion != null) 'base_version': baseVersion,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChangeLogRowsCompanion copyWith({
    Value<int>? seq,
    Value<String>? changeId,
    Value<String>? changedTable,
    Value<String>? recordId,
    Value<String>? operation,
    Value<String>? payload,
    Value<int>? baseVersion,
    Value<DateTime>? createdAt,
  }) {
    return ChangeLogRowsCompanion(
      seq: seq ?? this.seq,
      changeId: changeId ?? this.changeId,
      changedTable: changedTable ?? this.changedTable,
      recordId: recordId ?? this.recordId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      baseVersion: baseVersion ?? this.baseVersion,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<String>(changeId.value);
    }
    if (changedTable.present) {
      map['table_name'] = Variable<String>(changedTable.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ChangeLogRowsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogRowsCompanion(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('changedTable: $changedTable, ')
          ..write('recordId: $recordId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncStateRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastServerVersionMeta = const VerificationMeta(
    'lastServerVersion',
  );
  @override
  late final GeneratedColumn<int> lastServerVersion = GeneratedColumn<int>(
    'last_server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> lastSyncAt =
      GeneratedColumn<String>(
        'last_sync_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SyncStatesTable.$converterlastSyncAtn);
  @override
  List<GeneratedColumn> get $columns => [id, lastServerVersion, lastSyncAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_server_version')) {
      context.handle(
        _lastServerVersionMeta,
        lastServerVersion.isAcceptableOrUnknown(
          data['last_server_version']!,
          _lastServerVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastServerVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_server_version'],
      )!,
      lastSyncAt: $SyncStatesTable.$converterlastSyncAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_sync_at'],
        ),
      ),
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DateTime, String, String> $converterlastSyncAt =
      const UtcDateTimeConverter();
  static JsonTypeConverter2<DateTime?, String?, String?> $converterlastSyncAtn =
      JsonTypeConverter2.asNullable($converterlastSyncAt);
}

class SyncStateRecord extends DataClass implements Insertable<SyncStateRecord> {
  final int id;
  final int lastServerVersion;
  final DateTime? lastSyncAt;
  const SyncStateRecord({
    required this.id,
    required this.lastServerVersion,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_server_version'] = Variable<int>(lastServerVersion);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<String>(
        $SyncStatesTable.$converterlastSyncAtn.toSql(lastSyncAt),
      );
    }
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      id: Value(id),
      lastServerVersion: Value(lastServerVersion),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
    );
  }

  factory SyncStateRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRecord(
      id: serializer.fromJson<int>(json['id']),
      lastServerVersion: serializer.fromJson<int>(json['last_server_version']),
      lastSyncAt: $SyncStatesTable.$converterlastSyncAtn.fromJson(
        serializer.fromJson<String?>(json['last_sync_at']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'last_server_version': serializer.toJson<int>(lastServerVersion),
      'last_sync_at': serializer.toJson<String?>(
        $SyncStatesTable.$converterlastSyncAtn.toJson(lastSyncAt),
      ),
    };
  }

  SyncStateRecord copyWith({
    int? id,
    int? lastServerVersion,
    Value<DateTime?> lastSyncAt = const Value.absent(),
  }) => SyncStateRecord(
    id: id ?? this.id,
    lastServerVersion: lastServerVersion ?? this.lastServerVersion,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  SyncStateRecord copyWithCompanion(SyncStatesCompanion data) {
    return SyncStateRecord(
      id: data.id.present ? data.id.value : this.id,
      lastServerVersion: data.lastServerVersion.present
          ? data.lastServerVersion.value
          : this.lastServerVersion,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRecord(')
          ..write('id: $id, ')
          ..write('lastServerVersion: $lastServerVersion, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastServerVersion, lastSyncAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRecord &&
          other.id == this.id &&
          other.lastServerVersion == this.lastServerVersion &&
          other.lastSyncAt == this.lastSyncAt);
}

class SyncStatesCompanion extends UpdateCompanion<SyncStateRecord> {
  final Value<int> id;
  final Value<int> lastServerVersion;
  final Value<DateTime?> lastSyncAt;
  const SyncStatesCompanion({
    this.id = const Value.absent(),
    this.lastServerVersion = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    this.id = const Value.absent(),
    this.lastServerVersion = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
  });
  static Insertable<SyncStateRecord> custom({
    Expression<int>? id,
    Expression<int>? lastServerVersion,
    Expression<String>? lastSyncAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastServerVersion != null) 'last_server_version': lastServerVersion,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
    });
  }

  SyncStatesCompanion copyWith({
    Value<int>? id,
    Value<int>? lastServerVersion,
    Value<DateTime?>? lastSyncAt,
  }) {
    return SyncStatesCompanion(
      id: id ?? this.id,
      lastServerVersion: lastServerVersion ?? this.lastServerVersion,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastServerVersion.present) {
      map['last_server_version'] = Variable<int>(lastServerVersion.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<String>(
        $SyncStatesTable.$converterlastSyncAtn.toSql(lastSyncAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('id: $id, ')
          ..write('lastServerVersion: $lastServerVersion, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $UserAccountsTable userAccounts = $UserAccountsTable(this);
  late final $MissionStatementsTable missionStatements =
      $MissionStatementsTable(this);
  late final $MissionStatementVersionsTable missionStatementVersions =
      $MissionStatementVersionsTable(this);
  late final $FocusAreasTable focusAreas = $FocusAreasTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $SubtasksTable subtasks = $SubtasksTable(this);
  late final $ChecklistItemsTable checklistItems = $ChecklistItemsTable(this);
  late final $ContextsTable contexts = $ContextsTable(this);
  late final $TaskContextsTable taskContexts = $TaskContextsTable(this);
  late final $InboxItemsTable inboxItems = $InboxItemsTable(this);
  late final $DeadlineRepresentationsTable deadlineRepresentations =
      $DeadlineRepresentationsTable(this);
  late final $TimeSpentEntriesTable timeSpentEntries = $TimeSpentEntriesTable(
    this,
  );
  late final $AppointmentsTable appointments = $AppointmentsTable(this);
  late final $ChangeLogRowsTable changeLogRows = $ChangeLogRowsTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userAccounts,
    missionStatements,
    missionStatementVersions,
    focusAreas,
    tasks,
    subtasks,
    checklistItems,
    contexts,
    taskContexts,
    inboxItems,
    deadlineRepresentations,
    timeSpentEntries,
    appointments,
    changeLogRows,
    syncStates,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'task',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subtask', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'task',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('checklist_item', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'task',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('task_context', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'context',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('task_context', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'task',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deadline_representation', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'task',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('time_spent_entry', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UserAccountsTableCreateCompanionBuilder =
    UserAccountsCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String id,
      required String name,
      required String email,
      required String authProvider,
      Value<String> weeklyReviewDay,
      Value<String> weeklyReviewTime,
      Value<bool> reviewReminderEnabled,
      Value<DateTime?> lastReviewAt,
      Value<int> rowid,
    });
typedef $$UserAccountsTableUpdateCompanionBuilder =
    UserAccountsCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> id,
      Value<String> name,
      Value<String> email,
      Value<String> authProvider,
      Value<String> weeklyReviewDay,
      Value<String> weeklyReviewTime,
      Value<bool> reviewReminderEnabled,
      Value<DateTime?> lastReviewAt,
      Value<int> rowid,
    });

final class $$UserAccountsTableReferences
    extends
        BaseReferences<_$LocalDatabase, $UserAccountsTable, UserAccountRecord> {
  $$UserAccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $MissionStatementsTable,
    List<MissionStatementRecord>
  >
  _missionStatementsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.missionStatements,
        aliasName: 'user_account__id__mission_statement__owner_id',
      );

  $$MissionStatementsTableProcessedTableManager get missionStatementsRefs {
    final manager = $$MissionStatementsTableTableManager(
      $_db,
      $_db.missionStatements,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _missionStatementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MissionStatementVersionsTable,
    List<MissionStatementVersionRecord>
  >
  _missionStatementVersionsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.missionStatementVersions,
        aliasName: 'user_account__id__mission_statement_version__owner_id',
      );

  $$MissionStatementVersionsTableProcessedTableManager
  get missionStatementVersionsRefs {
    final manager = $$MissionStatementVersionsTableTableManager(
      $_db,
      $_db.missionStatementVersions,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _missionStatementVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FocusAreasTable, List<FocusAreaRecord>>
  _focusAreasRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.focusAreas,
    aliasName: 'user_account__id__focus_area__owner_id',
  );

  $$FocusAreasTableProcessedTableManager get focusAreasRefs {
    final manager = $$FocusAreasTableTableManager(
      $_db,
      $_db.focusAreas,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_focusAreasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TasksTable, List<TaskRecord>> _tasksRefsTable(
    _$LocalDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'user_account__id__task__owner_id',
  );

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SubtasksTable, List<SubtaskRecord>>
  _subtasksRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.subtasks,
    aliasName: 'user_account__id__subtask__owner_id',
  );

  $$SubtasksTableProcessedTableManager get subtasksRefs {
    final manager = $$SubtasksTableTableManager(
      $_db,
      $_db.subtasks,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subtasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChecklistItemsTable, List<ChecklistItemRecord>>
  _checklistItemsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.checklistItems,
    aliasName: 'user_account__id__checklist_item__owner_id',
  );

  $$ChecklistItemsTableProcessedTableManager get checklistItemsRefs {
    final manager = $$ChecklistItemsTableTableManager(
      $_db,
      $_db.checklistItems,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checklistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ContextsTable, List<ContextRecord>>
  _contextsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.contexts,
    aliasName: 'user_account__id__context__owner_id',
  );

  $$ContextsTableProcessedTableManager get contextsRefs {
    final manager = $$ContextsTableTableManager(
      $_db,
      $_db.contexts,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_contextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaskContextsTable, List<TaskContextRecord>>
  _taskContextsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.taskContexts,
    aliasName: 'user_account__id__task_context__owner_id',
  );

  $$TaskContextsTableProcessedTableManager get taskContextsRefs {
    final manager = $$TaskContextsTableTableManager(
      $_db,
      $_db.taskContexts,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InboxItemsTable, List<InboxItemRecord>>
  _inboxItemsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.inboxItems,
    aliasName: 'user_account__id__inbox_item__owner_id',
  );

  $$InboxItemsTableProcessedTableManager get inboxItemsRefs {
    final manager = $$InboxItemsTableTableManager(
      $_db,
      $_db.inboxItems,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_inboxItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DeadlineRepresentationsTable,
    List<DeadlineRepresentationRecord>
  >
  _deadlineRepresentationsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deadlineRepresentations,
        aliasName: 'user_account__id__deadline_representation__owner_id',
      );

  $$DeadlineRepresentationsTableProcessedTableManager
  get deadlineRepresentationsRefs {
    final manager = $$DeadlineRepresentationsTableTableManager(
      $_db,
      $_db.deadlineRepresentations,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deadlineRepresentationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimeSpentEntriesTable, List<TimeSpentEntryRecord>>
  _timeSpentEntriesRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.timeSpentEntries,
        aliasName: 'user_account__id__time_spent_entry__owner_id',
      );

  $$TimeSpentEntriesTableProcessedTableManager get timeSpentEntriesRefs {
    final manager = $$TimeSpentEntriesTableTableManager(
      $_db,
      $_db.timeSpentEntries,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _timeSpentEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UserAccountsTableFilterComposer
    extends Composer<_$LocalDatabase, $UserAccountsTable> {
  $$UserAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authProvider => $composableBuilder(
    column: $table.authProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weeklyReviewDay => $composableBuilder(
    column: $table.weeklyReviewDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weeklyReviewTime => $composableBuilder(
    column: $table.weeklyReviewTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reviewReminderEnabled => $composableBuilder(
    column: $table.reviewReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> missionStatementsRefs(
    Expression<bool> Function($$MissionStatementsTableFilterComposer f) f,
  ) {
    final $$MissionStatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableFilterComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> missionStatementVersionsRefs(
    Expression<bool> Function($$MissionStatementVersionsTableFilterComposer f)
    f,
  ) {
    final $$MissionStatementVersionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionStatementVersions,
          getReferencedColumn: (t) => t.ownerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementVersionsTableFilterComposer(
                $db: $db,
                $table: $db.missionStatementVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> focusAreasRefs(
    Expression<bool> Function($$FocusAreasTableFilterComposer f) f,
  ) {
    final $$FocusAreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableFilterComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tasksRefs(
    Expression<bool> Function($$TasksTableFilterComposer f) f,
  ) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> subtasksRefs(
    Expression<bool> Function($$SubtasksTableFilterComposer f) f,
  ) {
    final $$SubtasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtasks,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtasksTableFilterComposer(
            $db: $db,
            $table: $db.subtasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checklistItemsRefs(
    Expression<bool> Function($$ChecklistItemsTableFilterComposer f) f,
  ) {
    final $$ChecklistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableFilterComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contextsRefs(
    Expression<bool> Function($$ContextsTableFilterComposer f) f,
  ) {
    final $$ContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableFilterComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taskContextsRefs(
    Expression<bool> Function($$TaskContextsTableFilterComposer f) f,
  ) {
    final $$TaskContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskContexts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskContextsTableFilterComposer(
            $db: $db,
            $table: $db.taskContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inboxItemsRefs(
    Expression<bool> Function($$InboxItemsTableFilterComposer f) f,
  ) {
    final $$InboxItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inboxItems,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InboxItemsTableFilterComposer(
            $db: $db,
            $table: $db.inboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deadlineRepresentationsRefs(
    Expression<bool> Function($$DeadlineRepresentationsTableFilterComposer f) f,
  ) {
    final $$DeadlineRepresentationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deadlineRepresentations,
          getReferencedColumn: (t) => t.ownerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeadlineRepresentationsTableFilterComposer(
                $db: $db,
                $table: $db.deadlineRepresentations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> timeSpentEntriesRefs(
    Expression<bool> Function($$TimeSpentEntriesTableFilterComposer f) f,
  ) {
    final $$TimeSpentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeSpentEntries,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeSpentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.timeSpentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserAccountsTableOrderingComposer
    extends Composer<_$LocalDatabase, $UserAccountsTable> {
  $$UserAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authProvider => $composableBuilder(
    column: $table.authProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weeklyReviewDay => $composableBuilder(
    column: $table.weeklyReviewDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weeklyReviewTime => $composableBuilder(
    column: $table.weeklyReviewTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reviewReminderEnabled => $composableBuilder(
    column: $table.reviewReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReviewAt => $composableBuilder(
    column: $table.lastReviewAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserAccountsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $UserAccountsTable> {
  $$UserAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get authProvider => $composableBuilder(
    column: $table.authProvider,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weeklyReviewDay => $composableBuilder(
    column: $table.weeklyReviewDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weeklyReviewTime => $composableBuilder(
    column: $table.weeklyReviewTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reviewReminderEnabled => $composableBuilder(
    column: $table.reviewReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get lastReviewAt =>
      $composableBuilder(
        column: $table.lastReviewAt,
        builder: (column) => column,
      );

  Expression<T> missionStatementsRefs<T extends Object>(
    Expression<T> Function($$MissionStatementsTableAnnotationComposer a) f,
  ) {
    final $$MissionStatementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionStatements,
          getReferencedColumn: (t) => t.ownerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementsTableAnnotationComposer(
                $db: $db,
                $table: $db.missionStatements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> missionStatementVersionsRefs<T extends Object>(
    Expression<T> Function($$MissionStatementVersionsTableAnnotationComposer a)
    f,
  ) {
    final $$MissionStatementVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionStatementVersions,
          getReferencedColumn: (t) => t.ownerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.missionStatementVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> focusAreasRefs<T extends Object>(
    Expression<T> Function($$FocusAreasTableAnnotationComposer a) f,
  ) {
    final $$FocusAreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableAnnotationComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($$TasksTableAnnotationComposer a) f,
  ) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> subtasksRefs<T extends Object>(
    Expression<T> Function($$SubtasksTableAnnotationComposer a) f,
  ) {
    final $$SubtasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtasks,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtasksTableAnnotationComposer(
            $db: $db,
            $table: $db.subtasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checklistItemsRefs<T extends Object>(
    Expression<T> Function($$ChecklistItemsTableAnnotationComposer a) f,
  ) {
    final $$ChecklistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> contextsRefs<T extends Object>(
    Expression<T> Function($$ContextsTableAnnotationComposer a) f,
  ) {
    final $$ContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taskContextsRefs<T extends Object>(
    Expression<T> Function($$TaskContextsTableAnnotationComposer a) f,
  ) {
    final $$TaskContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskContexts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inboxItemsRefs<T extends Object>(
    Expression<T> Function($$InboxItemsTableAnnotationComposer a) f,
  ) {
    final $$InboxItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inboxItems,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InboxItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deadlineRepresentationsRefs<T extends Object>(
    Expression<T> Function($$DeadlineRepresentationsTableAnnotationComposer a)
    f,
  ) {
    final $$DeadlineRepresentationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deadlineRepresentations,
          getReferencedColumn: (t) => t.ownerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeadlineRepresentationsTableAnnotationComposer(
                $db: $db,
                $table: $db.deadlineRepresentations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> timeSpentEntriesRefs<T extends Object>(
    Expression<T> Function($$TimeSpentEntriesTableAnnotationComposer a) f,
  ) {
    final $$TimeSpentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeSpentEntries,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeSpentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.timeSpentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserAccountsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $UserAccountsTable,
          UserAccountRecord,
          $$UserAccountsTableFilterComposer,
          $$UserAccountsTableOrderingComposer,
          $$UserAccountsTableAnnotationComposer,
          $$UserAccountsTableCreateCompanionBuilder,
          $$UserAccountsTableUpdateCompanionBuilder,
          (UserAccountRecord, $$UserAccountsTableReferences),
          UserAccountRecord,
          PrefetchHooks Function({
            bool missionStatementsRefs,
            bool missionStatementVersionsRefs,
            bool focusAreasRefs,
            bool tasksRefs,
            bool subtasksRefs,
            bool checklistItemsRefs,
            bool contextsRefs,
            bool taskContextsRefs,
            bool inboxItemsRefs,
            bool deadlineRepresentationsRefs,
            bool timeSpentEntriesRefs,
          })
        > {
  $$UserAccountsTableTableManager(_$LocalDatabase db, $UserAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> authProvider = const Value.absent(),
                Value<String> weeklyReviewDay = const Value.absent(),
                Value<String> weeklyReviewTime = const Value.absent(),
                Value<bool> reviewReminderEnabled = const Value.absent(),
                Value<DateTime?> lastReviewAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserAccountsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                name: name,
                email: email,
                authProvider: authProvider,
                weeklyReviewDay: weeklyReviewDay,
                weeklyReviewTime: weeklyReviewTime,
                reviewReminderEnabled: reviewReminderEnabled,
                lastReviewAt: lastReviewAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String name,
                required String email,
                required String authProvider,
                Value<String> weeklyReviewDay = const Value.absent(),
                Value<String> weeklyReviewTime = const Value.absent(),
                Value<bool> reviewReminderEnabled = const Value.absent(),
                Value<DateTime?> lastReviewAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserAccountsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                name: name,
                email: email,
                authProvider: authProvider,
                weeklyReviewDay: weeklyReviewDay,
                weeklyReviewTime: weeklyReviewTime,
                reviewReminderEnabled: reviewReminderEnabled,
                lastReviewAt: lastReviewAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserAccountsTable, UserAccountRecord>(table),
                  $$UserAccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                missionStatementsRefs = false,
                missionStatementVersionsRefs = false,
                focusAreasRefs = false,
                tasksRefs = false,
                subtasksRefs = false,
                checklistItemsRefs = false,
                contextsRefs = false,
                taskContextsRefs = false,
                inboxItemsRefs = false,
                deadlineRepresentationsRefs = false,
                timeSpentEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (missionStatementsRefs) db.missionStatements,
                    if (missionStatementVersionsRefs)
                      db.missionStatementVersions,
                    if (focusAreasRefs) db.focusAreas,
                    if (tasksRefs) db.tasks,
                    if (subtasksRefs) db.subtasks,
                    if (checklistItemsRefs) db.checklistItems,
                    if (contextsRefs) db.contexts,
                    if (taskContextsRefs) db.taskContexts,
                    if (inboxItemsRefs) db.inboxItems,
                    if (deadlineRepresentationsRefs) db.deadlineRepresentations,
                    if (timeSpentEntriesRefs) db.timeSpentEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (missionStatementsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          MissionStatementRecord,
                          $MissionStatementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._missionStatementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).missionStatementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (missionStatementVersionsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          MissionStatementVersionRecord,
                          $MissionStatementVersionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._missionStatementVersionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).missionStatementVersionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (focusAreasRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          FocusAreaRecord,
                          $FocusAreasTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._focusAreasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).focusAreasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (tasksRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          TaskRecord,
                          $TasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._tasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).tasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (subtasksRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          SubtaskRecord,
                          $SubtasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._subtasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).subtasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (checklistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          ChecklistItemRecord,
                          $ChecklistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._checklistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).checklistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (contextsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          ContextRecord,
                          $ContextsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._contextsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).contextsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (taskContextsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          TaskContextRecord,
                          $TaskContextsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._taskContextsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).taskContextsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (inboxItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          InboxItemRecord,
                          $InboxItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._inboxItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).inboxItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (deadlineRepresentationsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          DeadlineRepresentationRecord,
                          $DeadlineRepresentationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._deadlineRepresentationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).deadlineRepresentationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (timeSpentEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          UserAccountRecord,
                          $UserAccountsTable,
                          TimeSpentEntryRecord,
                          $TimeSpentEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserAccountsTableReferences
                              ._timeSpentEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).timeSpentEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UserAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $UserAccountsTable,
      UserAccountRecord,
      $$UserAccountsTableFilterComposer,
      $$UserAccountsTableOrderingComposer,
      $$UserAccountsTableAnnotationComposer,
      $$UserAccountsTableCreateCompanionBuilder,
      $$UserAccountsTableUpdateCompanionBuilder,
      (UserAccountRecord, $$UserAccountsTableReferences),
      UserAccountRecord,
      PrefetchHooks Function({
        bool missionStatementsRefs,
        bool missionStatementVersionsRefs,
        bool focusAreasRefs,
        bool tasksRefs,
        bool subtasksRefs,
        bool checklistItemsRefs,
        bool contextsRefs,
        bool taskContextsRefs,
        bool inboxItemsRefs,
        bool deadlineRepresentationsRefs,
        bool timeSpentEntriesRefs,
      })
    >;
typedef $$MissionStatementsTableCreateCompanionBuilder =
    MissionStatementsCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String id,
      required String ownerId,
      required int currentVersion,
      required DateTime lastUpdated,
      Value<int> rowid,
    });
typedef $$MissionStatementsTableUpdateCompanionBuilder =
    MissionStatementsCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> id,
      Value<String> ownerId,
      Value<int> currentVersion,
      Value<DateTime> lastUpdated,
      Value<int> rowid,
    });

final class $$MissionStatementsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $MissionStatementsTable,
          MissionStatementRecord
        > {
  $$MissionStatementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) => db.userAccounts
      .createAlias('mission_statement__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MissionStatementVersionsTable,
    List<MissionStatementVersionRecord>
  >
  _missionStatementVersionsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.missionStatementVersions,
        aliasName: 'mission_statement__id__mission_statement_version__mission_statement_id',
      );

  $$MissionStatementVersionsTableProcessedTableManager
  get missionStatementVersionsRefs {
    final manager =
        $$MissionStatementVersionsTableTableManager(
          $_db,
          $_db.missionStatementVersions,
        ).filter(
          (f) => f.missionStatementId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _missionStatementVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FocusAreasTable, List<FocusAreaRecord>>
  _focusAreasRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.focusAreas,
    aliasName: 'mission_statement__id__focus_area__mission_statement_id',
  );

  $$FocusAreasTableProcessedTableManager get focusAreasRefs {
    final manager = $$FocusAreasTableTableManager($_db, $_db.focusAreas).filter(
      (f) => f.missionStatementId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_focusAreasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TasksTable, List<TaskRecord>> _tasksRefsTable(
    _$LocalDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'mission_statement__id__task__mission_statement_id',
  );

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager($_db, $_db.tasks).filter(
      (f) => f.missionStatementId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MissionStatementsTableFilterComposer
    extends Composer<_$LocalDatabase, $MissionStatementsTable> {
  $$MissionStatementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get lastUpdated =>
      $composableBuilder(
        column: $table.lastUpdated,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> missionStatementVersionsRefs(
    Expression<bool> Function($$MissionStatementVersionsTableFilterComposer f)
    f,
  ) {
    final $$MissionStatementVersionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionStatementVersions,
          getReferencedColumn: (t) => t.missionStatementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementVersionsTableFilterComposer(
                $db: $db,
                $table: $db.missionStatementVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> focusAreasRefs(
    Expression<bool> Function($$FocusAreasTableFilterComposer f) f,
  ) {
    final $$FocusAreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.missionStatementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableFilterComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tasksRefs(
    Expression<bool> Function($$TasksTableFilterComposer f) f,
  ) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.missionStatementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MissionStatementsTableOrderingComposer
    extends Composer<_$LocalDatabase, $MissionStatementsTable> {
  $$MissionStatementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MissionStatementsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $MissionStatementsTable> {
  $$MissionStatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get lastUpdated =>
      $composableBuilder(
        column: $table.lastUpdated,
        builder: (column) => column,
      );

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> missionStatementVersionsRefs<T extends Object>(
    Expression<T> Function($$MissionStatementVersionsTableAnnotationComposer a)
    f,
  ) {
    final $$MissionStatementVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionStatementVersions,
          getReferencedColumn: (t) => t.missionStatementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.missionStatementVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> focusAreasRefs<T extends Object>(
    Expression<T> Function($$FocusAreasTableAnnotationComposer a) f,
  ) {
    final $$FocusAreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.missionStatementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableAnnotationComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($$TasksTableAnnotationComposer a) f,
  ) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.missionStatementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MissionStatementsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $MissionStatementsTable,
          MissionStatementRecord,
          $$MissionStatementsTableFilterComposer,
          $$MissionStatementsTableOrderingComposer,
          $$MissionStatementsTableAnnotationComposer,
          $$MissionStatementsTableCreateCompanionBuilder,
          $$MissionStatementsTableUpdateCompanionBuilder,
          (MissionStatementRecord, $$MissionStatementsTableReferences),
          MissionStatementRecord,
          PrefetchHooks Function({
            bool ownerId,
            bool missionStatementVersionsRefs,
            bool focusAreasRefs,
            bool tasksRefs,
          })
        > {
  $$MissionStatementsTableTableManager(
    _$LocalDatabase db,
    $MissionStatementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionStatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MissionStatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MissionStatementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> currentVersion = const Value.absent(),
                Value<DateTime> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissionStatementsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                currentVersion: currentVersion,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required int currentVersion,
                required DateTime lastUpdated,
                Value<int> rowid = const Value.absent(),
              }) => MissionStatementsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                currentVersion: currentVersion,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MissionStatementsTable, MissionStatementRecord>(
                    table,
                  ),
                  $$MissionStatementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ownerId = false,
                missionStatementVersionsRefs = false,
                focusAreasRefs = false,
                tasksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (missionStatementVersionsRefs)
                      db.missionStatementVersions,
                    if (focusAreasRefs) db.focusAreas,
                    if (tasksRefs) db.tasks,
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
                        if (ownerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ownerId,
                            referencedTable: $$MissionStatementsTableReferences
                                ._ownerIdTable(db),
                            referencedColumn: $$MissionStatementsTableReferences
                                ._ownerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (missionStatementVersionsRefs)
                        await $_getPrefetchedDataByColumns<
                          MissionStatementRecord,
                          $MissionStatementsTable,
                          MissionStatementVersionRecord,
                          $MissionStatementVersionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MissionStatementsTableReferences
                              ._missionStatementVersionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MissionStatementsTableReferences(
                                db,
                                table,
                                p0,
                              ).missionStatementVersionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'mission_statement_id',
                          typedResults: items,
                        ),
                      if (focusAreasRefs)
                        await $_getPrefetchedDataByColumns<
                          MissionStatementRecord,
                          $MissionStatementsTable,
                          FocusAreaRecord,
                          $FocusAreasTable
                        >(
                          currentTable: table,
                          referencedTable: $$MissionStatementsTableReferences
                              ._focusAreasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MissionStatementsTableReferences(
                                db,
                                table,
                                p0,
                              ).focusAreasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'mission_statement_id',
                          typedResults: items,
                        ),
                      if (tasksRefs)
                        await $_getPrefetchedDataByColumns<
                          MissionStatementRecord,
                          $MissionStatementsTable,
                          TaskRecord,
                          $TasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$MissionStatementsTableReferences
                              ._tasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MissionStatementsTableReferences(
                                db,
                                table,
                                p0,
                              ).tasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'mission_statement_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MissionStatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $MissionStatementsTable,
      MissionStatementRecord,
      $$MissionStatementsTableFilterComposer,
      $$MissionStatementsTableOrderingComposer,
      $$MissionStatementsTableAnnotationComposer,
      $$MissionStatementsTableCreateCompanionBuilder,
      $$MissionStatementsTableUpdateCompanionBuilder,
      (MissionStatementRecord, $$MissionStatementsTableReferences),
      MissionStatementRecord,
      PrefetchHooks Function({
        bool ownerId,
        bool missionStatementVersionsRefs,
        bool focusAreasRefs,
        bool tasksRefs,
      })
    >;
typedef $$MissionStatementVersionsTableCreateCompanionBuilder =
    MissionStatementVersionsCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String id,
      required String ownerId,
      required String missionStatementId,
      required int versionNo,
      required String content,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MissionStatementVersionsTableUpdateCompanionBuilder =
    MissionStatementVersionsCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> id,
      Value<String> ownerId,
      Value<String> missionStatementId,
      Value<int> versionNo,
      Value<String> content,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MissionStatementVersionsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $MissionStatementVersionsTable,
          MissionStatementVersionRecord
        > {
  $$MissionStatementVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) => db.userAccounts
      .createAlias('mission_statement_version__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MissionStatementsTable _missionStatementIdTable(
    _$LocalDatabase db,
  ) => db.missionStatements.createAlias(
    'mission_statement_version__mission_statement_id__mission_statement__id',
  );

  $$MissionStatementsTableProcessedTableManager get missionStatementId {
    final $_column = $_itemColumn<String>('mission_statement_id')!;

    final manager = $$MissionStatementsTableTableManager(
      $_db,
      $_db.missionStatements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_missionStatementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MissionStatementVersionsTableFilterComposer
    extends Composer<_$LocalDatabase, $MissionStatementVersionsTable> {
  $$MissionStatementVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionNo => $composableBuilder(
    column: $table.versionNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableFilterComposer get missionStatementId {
    final $$MissionStatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.missionStatementId,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableFilterComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MissionStatementVersionsTableOrderingComposer
    extends Composer<_$LocalDatabase, $MissionStatementVersionsTable> {
  $$MissionStatementVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionNo => $composableBuilder(
    column: $table.versionNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableOrderingComposer get missionStatementId {
    final $$MissionStatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.missionStatementId,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableOrderingComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MissionStatementVersionsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $MissionStatementVersionsTable> {
  $$MissionStatementVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get versionNo =>
      $composableBuilder(column: $table.versionNo, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableAnnotationComposer get missionStatementId {
    final $$MissionStatementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.missionStatementId,
          referencedTable: $db.missionStatements,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementsTableAnnotationComposer(
                $db: $db,
                $table: $db.missionStatements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MissionStatementVersionsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $MissionStatementVersionsTable,
          MissionStatementVersionRecord,
          $$MissionStatementVersionsTableFilterComposer,
          $$MissionStatementVersionsTableOrderingComposer,
          $$MissionStatementVersionsTableAnnotationComposer,
          $$MissionStatementVersionsTableCreateCompanionBuilder,
          $$MissionStatementVersionsTableUpdateCompanionBuilder,
          (
            MissionStatementVersionRecord,
            $$MissionStatementVersionsTableReferences,
          ),
          MissionStatementVersionRecord,
          PrefetchHooks Function({bool ownerId, bool missionStatementId})
        > {
  $$MissionStatementVersionsTableTableManager(
    _$LocalDatabase db,
    $MissionStatementVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionStatementVersionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MissionStatementVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MissionStatementVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> missionStatementId = const Value.absent(),
                Value<int> versionNo = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissionStatementVersionsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                missionStatementId: missionStatementId,
                versionNo: versionNo,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String missionStatementId,
                required int versionNo,
                required String content,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MissionStatementVersionsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                missionStatementId: missionStatementId,
                versionNo: versionNo,
                content: content,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MissionStatementVersionsTable,
                    MissionStatementVersionRecord
                  >(table),
                  $$MissionStatementVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({ownerId = false, missionStatementId = false}) {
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
                        if (ownerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ownerId,
                            referencedTable:
                                $$MissionStatementVersionsTableReferences
                                    ._ownerIdTable(db),
                            referencedColumn:
                                $$MissionStatementVersionsTableReferences
                                    ._ownerIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (missionStatementId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.missionStatementId,
                            referencedTable:
                                $$MissionStatementVersionsTableReferences
                                    ._missionStatementIdTable(db),
                            referencedColumn:
                                $$MissionStatementVersionsTableReferences
                                    ._missionStatementIdTable(db)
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

typedef $$MissionStatementVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $MissionStatementVersionsTable,
      MissionStatementVersionRecord,
      $$MissionStatementVersionsTableFilterComposer,
      $$MissionStatementVersionsTableOrderingComposer,
      $$MissionStatementVersionsTableAnnotationComposer,
      $$MissionStatementVersionsTableCreateCompanionBuilder,
      $$MissionStatementVersionsTableUpdateCompanionBuilder,
      (
        MissionStatementVersionRecord,
        $$MissionStatementVersionsTableReferences,
      ),
      MissionStatementVersionRecord,
      PrefetchHooks Function({bool ownerId, bool missionStatementId})
    >;
typedef $$FocusAreasTableCreateCompanionBuilder = FocusAreasCompanion Function({
  required DateTime updatedAt,
  Value<int> version,
  Value<bool> deleted,
  required String id,
  required String ownerId,
  required String missionStatementId,
  required String name,
  Value<String> description,
  Value<int> rowid,
});
typedef $$FocusAreasTableUpdateCompanionBuilder = FocusAreasCompanion Function({
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<bool> deleted,
  Value<String> id,
  Value<String> ownerId,
  Value<String> missionStatementId,
  Value<String> name,
  Value<String> description,
  Value<int> rowid,
});

final class $$FocusAreasTableReferences
    extends BaseReferences<_$LocalDatabase, $FocusAreasTable, FocusAreaRecord> {
  $$FocusAreasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('focus_area__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MissionStatementsTable _missionStatementIdTable(_$LocalDatabase db) =>
      db.missionStatements.createAlias(
        'focus_area__mission_statement_id__mission_statement__id',
      );

  $$MissionStatementsTableProcessedTableManager get missionStatementId {
    final $_column = $_itemColumn<String>('mission_statement_id')!;

    final manager = $$MissionStatementsTableTableManager(
      $_db,
      $_db.missionStatements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_missionStatementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TasksTable, List<TaskRecord>> _tasksRefsTable(
    _$LocalDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'focus_area__id__task__focus_area_id',
  );

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.focusAreaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FocusAreasTableFilterComposer
    extends Composer<_$LocalDatabase, $FocusAreasTable> {
  $$FocusAreasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableFilterComposer get missionStatementId {
    final $$MissionStatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.missionStatementId,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableFilterComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> tasksRefs(
    Expression<bool> Function($$TasksTableFilterComposer f) f,
  ) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.focusAreaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FocusAreasTableOrderingComposer
    extends Composer<_$LocalDatabase, $FocusAreasTable> {
  $$FocusAreasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableOrderingComposer get missionStatementId {
    final $$MissionStatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.missionStatementId,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableOrderingComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FocusAreasTableAnnotationComposer
    extends Composer<_$LocalDatabase, $FocusAreasTable> {
  $$FocusAreasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableAnnotationComposer get missionStatementId {
    final $$MissionStatementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.missionStatementId,
          referencedTable: $db.missionStatements,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementsTableAnnotationComposer(
                $db: $db,
                $table: $db.missionStatements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($$TasksTableAnnotationComposer a) f,
  ) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.focusAreaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FocusAreasTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $FocusAreasTable,
          FocusAreaRecord,
          $$FocusAreasTableFilterComposer,
          $$FocusAreasTableOrderingComposer,
          $$FocusAreasTableAnnotationComposer,
          $$FocusAreasTableCreateCompanionBuilder,
          $$FocusAreasTableUpdateCompanionBuilder,
          (FocusAreaRecord, $$FocusAreasTableReferences),
          FocusAreaRecord,
          PrefetchHooks Function({
            bool ownerId,
            bool missionStatementId,
            bool tasksRefs,
          })
        > {
  $$FocusAreasTableTableManager(_$LocalDatabase db, $FocusAreasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusAreasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusAreasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusAreasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> missionStatementId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusAreasCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                missionStatementId: missionStatementId,
                name: name,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String missionStatementId,
                required String name,
                Value<String> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusAreasCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                missionStatementId: missionStatementId,
                name: name,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FocusAreasTable, FocusAreaRecord>(table),
                  $$FocusAreasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ownerId = false,
                missionStatementId = false,
                tasksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (tasksRefs) db.tasks],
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
                        if (ownerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ownerId,
                            referencedTable: $$FocusAreasTableReferences
                                ._ownerIdTable(db),
                            referencedColumn: $$FocusAreasTableReferences
                                ._ownerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (missionStatementId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.missionStatementId,
                            referencedTable: $$FocusAreasTableReferences
                                ._missionStatementIdTable(db),
                            referencedColumn: $$FocusAreasTableReferences
                                ._missionStatementIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tasksRefs)
                        await $_getPrefetchedDataByColumns<
                          FocusAreaRecord,
                          $FocusAreasTable,
                          TaskRecord,
                          $TasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$FocusAreasTableReferences
                              ._tasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FocusAreasTableReferences(
                                db,
                                table,
                                p0,
                              ).tasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'focus_area_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FocusAreasTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $FocusAreasTable,
      FocusAreaRecord,
      $$FocusAreasTableFilterComposer,
      $$FocusAreasTableOrderingComposer,
      $$FocusAreasTableAnnotationComposer,
      $$FocusAreasTableCreateCompanionBuilder,
      $$FocusAreasTableUpdateCompanionBuilder,
      (FocusAreaRecord, $$FocusAreasTableReferences),
      FocusAreaRecord,
      PrefetchHooks Function({
        bool ownerId,
        bool missionStatementId,
        bool tasksRefs,
      })
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required DateTime updatedAt,
  Value<int> version,
  Value<bool> deleted,
  required String id,
  required String ownerId,
  required String title,
  Value<String> description,
  Value<DateTime?> dueDate,
  Value<String?> location,
  required String priority,
  required String status,
  Value<String?> quadrant,
  Value<bool> nextAction,
  Value<bool> archived,
  Value<String?> missionStatementId,
  Value<String?> focusAreaId,
  Value<String?> sourceAppointmentRef,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<bool> deleted,
  Value<String> id,
  Value<String> ownerId,
  Value<String> title,
  Value<String> description,
  Value<DateTime?> dueDate,
  Value<String?> location,
  Value<String> priority,
  Value<String> status,
  Value<String?> quadrant,
  Value<bool> nextAction,
  Value<bool> archived,
  Value<String?> missionStatementId,
  Value<String?> focusAreaId,
  Value<String?> sourceAppointmentRef,
  Value<int> rowid,
});

final class $$TasksTableReferences
    extends BaseReferences<_$LocalDatabase, $TasksTable, TaskRecord> {
  $$TasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('task__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MissionStatementsTable _missionStatementIdTable(_$LocalDatabase db) =>
      db.missionStatements.createAlias(
        'task__mission_statement_id__mission_statement__id',
      );

  $$MissionStatementsTableProcessedTableManager? get missionStatementId {
    final $_column = $_itemColumn<String>('mission_statement_id');
    if ($_column == null) return null;
    final manager = $$MissionStatementsTableTableManager(
      $_db,
      $_db.missionStatements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_missionStatementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FocusAreasTable _focusAreaIdTable(_$LocalDatabase db) =>
      db.focusAreas.createAlias('task__focus_area_id__focus_area__id');

  $$FocusAreasTableProcessedTableManager? get focusAreaId {
    final $_column = $_itemColumn<String>('focus_area_id');
    if ($_column == null) return null;
    final manager = $$FocusAreasTableTableManager(
      $_db,
      $_db.focusAreas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_focusAreaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubtasksTable, List<SubtaskRecord>>
  _subtasksRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.subtasks,
    aliasName: 'task__id__subtask__task_id',
  );

  $$SubtasksTableProcessedTableManager get subtasksRefs {
    final manager = $$SubtasksTableTableManager(
      $_db,
      $_db.subtasks,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subtasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChecklistItemsTable, List<ChecklistItemRecord>>
  _checklistItemsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.checklistItems,
    aliasName: 'task__id__checklist_item__task_id',
  );

  $$ChecklistItemsTableProcessedTableManager get checklistItemsRefs {
    final manager = $$ChecklistItemsTableTableManager(
      $_db,
      $_db.checklistItems,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checklistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaskContextsTable, List<TaskContextRecord>>
  _taskContextsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.taskContexts,
    aliasName: 'task__id__task_context__task_id',
  );

  $$TaskContextsTableProcessedTableManager get taskContextsRefs {
    final manager = $$TaskContextsTableTableManager(
      $_db,
      $_db.taskContexts,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DeadlineRepresentationsTable,
    List<DeadlineRepresentationRecord>
  >
  _deadlineRepresentationsRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deadlineRepresentations,
        aliasName: 'task__id__deadline_representation__task_id',
      );

  $$DeadlineRepresentationsTableProcessedTableManager
  get deadlineRepresentationsRefs {
    final manager = $$DeadlineRepresentationsTableTableManager(
      $_db,
      $_db.deadlineRepresentations,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deadlineRepresentationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimeSpentEntriesTable, List<TimeSpentEntryRecord>>
  _timeSpentEntriesRefsTable(_$LocalDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.timeSpentEntries,
        aliasName: 'task__id__time_spent_entry__task_id',
      );

  $$TimeSpentEntriesTableProcessedTableManager get timeSpentEntriesRefs {
    final manager = $$TimeSpentEntriesTableTableManager(
      $_db,
      $_db.timeSpentEntries,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _timeSpentEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TasksTableFilterComposer
    extends Composer<_$LocalDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quadrant => $composableBuilder(
    column: $table.quadrant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get nextAction => $composableBuilder(
    column: $table.nextAction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceAppointmentRef => $composableBuilder(
    column: $table.sourceAppointmentRef,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableFilterComposer get missionStatementId {
    final $$MissionStatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.missionStatementId,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableFilterComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusAreasTableFilterComposer get focusAreaId {
    final $$FocusAreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusAreaId,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableFilterComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subtasksRefs(
    Expression<bool> Function($$SubtasksTableFilterComposer f) f,
  ) {
    final $$SubtasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtasks,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtasksTableFilterComposer(
            $db: $db,
            $table: $db.subtasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checklistItemsRefs(
    Expression<bool> Function($$ChecklistItemsTableFilterComposer f) f,
  ) {
    final $$ChecklistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableFilterComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taskContextsRefs(
    Expression<bool> Function($$TaskContextsTableFilterComposer f) f,
  ) {
    final $$TaskContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskContexts,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskContextsTableFilterComposer(
            $db: $db,
            $table: $db.taskContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deadlineRepresentationsRefs(
    Expression<bool> Function($$DeadlineRepresentationsTableFilterComposer f) f,
  ) {
    final $$DeadlineRepresentationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deadlineRepresentations,
          getReferencedColumn: (t) => t.taskId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeadlineRepresentationsTableFilterComposer(
                $db: $db,
                $table: $db.deadlineRepresentations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> timeSpentEntriesRefs(
    Expression<bool> Function($$TimeSpentEntriesTableFilterComposer f) f,
  ) {
    final $$TimeSpentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeSpentEntries,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeSpentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.timeSpentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableOrderingComposer
    extends Composer<_$LocalDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quadrant => $composableBuilder(
    column: $table.quadrant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get nextAction => $composableBuilder(
    column: $table.nextAction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceAppointmentRef => $composableBuilder(
    column: $table.sourceAppointmentRef,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableOrderingComposer get missionStatementId {
    final $$MissionStatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.missionStatementId,
      referencedTable: $db.missionStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MissionStatementsTableOrderingComposer(
            $db: $db,
            $table: $db.missionStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusAreasTableOrderingComposer get focusAreaId {
    final $$FocusAreasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusAreaId,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableOrderingComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasksTableAnnotationComposer
    extends Composer<_$LocalDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get quadrant =>
      $composableBuilder(column: $table.quadrant, builder: (column) => column);

  GeneratedColumn<bool> get nextAction => $composableBuilder(
    column: $table.nextAction,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<String> get sourceAppointmentRef => $composableBuilder(
    column: $table.sourceAppointmentRef,
    builder: (column) => column,
  );

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MissionStatementsTableAnnotationComposer get missionStatementId {
    final $$MissionStatementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.missionStatementId,
          referencedTable: $db.missionStatements,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionStatementsTableAnnotationComposer(
                $db: $db,
                $table: $db.missionStatements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$FocusAreasTableAnnotationComposer get focusAreaId {
    final $$FocusAreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusAreaId,
      referencedTable: $db.focusAreas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusAreasTableAnnotationComposer(
            $db: $db,
            $table: $db.focusAreas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subtasksRefs<T extends Object>(
    Expression<T> Function($$SubtasksTableAnnotationComposer a) f,
  ) {
    final $$SubtasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subtasks,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubtasksTableAnnotationComposer(
            $db: $db,
            $table: $db.subtasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checklistItemsRefs<T extends Object>(
    Expression<T> Function($$ChecklistItemsTableAnnotationComposer a) f,
  ) {
    final $$ChecklistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taskContextsRefs<T extends Object>(
    Expression<T> Function($$TaskContextsTableAnnotationComposer a) f,
  ) {
    final $$TaskContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskContexts,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deadlineRepresentationsRefs<T extends Object>(
    Expression<T> Function($$DeadlineRepresentationsTableAnnotationComposer a)
    f,
  ) {
    final $$DeadlineRepresentationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deadlineRepresentations,
          getReferencedColumn: (t) => t.taskId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeadlineRepresentationsTableAnnotationComposer(
                $db: $db,
                $table: $db.deadlineRepresentations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> timeSpentEntriesRefs<T extends Object>(
    Expression<T> Function($$TimeSpentEntriesTableAnnotationComposer a) f,
  ) {
    final $$TimeSpentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeSpentEntries,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeSpentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.timeSpentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $TasksTable,
          TaskRecord,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRecord, $$TasksTableReferences),
          TaskRecord,
          PrefetchHooks Function({
            bool ownerId,
            bool missionStatementId,
            bool focusAreaId,
            bool subtasksRefs,
            bool checklistItemsRefs,
            bool taskContextsRefs,
            bool deadlineRepresentationsRefs,
            bool timeSpentEntriesRefs,
          })
        > {
  $$TasksTableTableManager(_$LocalDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> quadrant = const Value.absent(),
                Value<bool> nextAction = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String?> missionStatementId = const Value.absent(),
                Value<String?> focusAreaId = const Value.absent(),
                Value<String?> sourceAppointmentRef = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                title: title,
                description: description,
                dueDate: dueDate,
                location: location,
                priority: priority,
                status: status,
                quadrant: quadrant,
                nextAction: nextAction,
                archived: archived,
                missionStatementId: missionStatementId,
                focusAreaId: focusAreaId,
                sourceAppointmentRef: sourceAppointmentRef,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String title,
                Value<String> description = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<String?> location = const Value.absent(),
                required String priority,
                required String status,
                Value<String?> quadrant = const Value.absent(),
                Value<bool> nextAction = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String?> missionStatementId = const Value.absent(),
                Value<String?> focusAreaId = const Value.absent(),
                Value<String?> sourceAppointmentRef = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                title: title,
                description: description,
                dueDate: dueDate,
                location: location,
                priority: priority,
                status: status,
                quadrant: quadrant,
                nextAction: nextAction,
                archived: archived,
                missionStatementId: missionStatementId,
                focusAreaId: focusAreaId,
                sourceAppointmentRef: sourceAppointmentRef,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, TaskRecord>(table),
                  $$TasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ownerId = false,
                missionStatementId = false,
                focusAreaId = false,
                subtasksRefs = false,
                checklistItemsRefs = false,
                taskContextsRefs = false,
                deadlineRepresentationsRefs = false,
                timeSpentEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subtasksRefs) db.subtasks,
                    if (checklistItemsRefs) db.checklistItems,
                    if (taskContextsRefs) db.taskContexts,
                    if (deadlineRepresentationsRefs) db.deadlineRepresentations,
                    if (timeSpentEntriesRefs) db.timeSpentEntries,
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
                        if (ownerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ownerId,
                            referencedTable: $$TasksTableReferences
                                ._ownerIdTable(db),
                            referencedColumn: $$TasksTableReferences
                                ._ownerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (missionStatementId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.missionStatementId,
                            referencedTable: $$TasksTableReferences
                                ._missionStatementIdTable(db),
                            referencedColumn: $$TasksTableReferences
                                ._missionStatementIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (focusAreaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.focusAreaId,
                            referencedTable: $$TasksTableReferences
                                ._focusAreaIdTable(db),
                            referencedColumn: $$TasksTableReferences
                                ._focusAreaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subtasksRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskRecord,
                          $TasksTable,
                          SubtaskRecord,
                          $SubtasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._subtasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).subtasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (checklistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskRecord,
                          $TasksTable,
                          ChecklistItemRecord,
                          $ChecklistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._checklistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).checklistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (taskContextsRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskRecord,
                          $TasksTable,
                          TaskContextRecord,
                          $TaskContextsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._taskContextsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).taskContextsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (deadlineRepresentationsRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskRecord,
                          $TasksTable,
                          DeadlineRepresentationRecord,
                          $DeadlineRepresentationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._deadlineRepresentationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).deadlineRepresentationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (timeSpentEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskRecord,
                          $TasksTable,
                          TimeSpentEntryRecord,
                          $TimeSpentEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._timeSpentEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).timeSpentEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $TasksTable,
      TaskRecord,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRecord, $$TasksTableReferences),
      TaskRecord,
      PrefetchHooks Function({
        bool ownerId,
        bool missionStatementId,
        bool focusAreaId,
        bool subtasksRefs,
        bool checklistItemsRefs,
        bool taskContextsRefs,
        bool deadlineRepresentationsRefs,
        bool timeSpentEntriesRefs,
      })
    >;
typedef $$SubtasksTableCreateCompanionBuilder = SubtasksCompanion Function({
  required DateTime updatedAt,
  Value<int> version,
  Value<bool> deleted,
  required String id,
  required String ownerId,
  required String taskId,
  required String title,
  required String status,
  Value<int> position,
  Value<int> rowid,
});
typedef $$SubtasksTableUpdateCompanionBuilder = SubtasksCompanion Function({
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<bool> deleted,
  Value<String> id,
  Value<String> ownerId,
  Value<String> taskId,
  Value<String> title,
  Value<String> status,
  Value<int> position,
  Value<int> rowid,
});

final class $$SubtasksTableReferences
    extends BaseReferences<_$LocalDatabase, $SubtasksTable, SubtaskRecord> {
  $$SubtasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('subtask__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _taskIdTable(_$LocalDatabase db) =>
      db.tasks.createAlias('subtask__task_id__task__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubtasksTableFilterComposer
    extends Composer<_$LocalDatabase, $SubtasksTable> {
  $$SubtasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtasksTableOrderingComposer
    extends Composer<_$LocalDatabase, $SubtasksTable> {
  $$SubtasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtasksTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SubtasksTable> {
  $$SubtasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubtasksTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SubtasksTable,
          SubtaskRecord,
          $$SubtasksTableFilterComposer,
          $$SubtasksTableOrderingComposer,
          $$SubtasksTableAnnotationComposer,
          $$SubtasksTableCreateCompanionBuilder,
          $$SubtasksTableUpdateCompanionBuilder,
          (SubtaskRecord, $$SubtasksTableReferences),
          SubtaskRecord,
          PrefetchHooks Function({bool ownerId, bool taskId})
        > {
  $$SubtasksTableTableManager(_$LocalDatabase db, $SubtasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubtasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubtasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubtasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubtasksCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                title: title,
                status: status,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String taskId,
                required String title,
                required String status,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubtasksCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                title: title,
                status: status,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubtasksTable, SubtaskRecord>(table),
                  $$SubtasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, taskId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$SubtasksTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$SubtasksTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$SubtasksTableReferences._taskIdTable(
                          db,
                        ),
                        referencedColumn: $$SubtasksTableReferences
                            ._taskIdTable(db)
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

typedef $$SubtasksTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SubtasksTable,
      SubtaskRecord,
      $$SubtasksTableFilterComposer,
      $$SubtasksTableOrderingComposer,
      $$SubtasksTableAnnotationComposer,
      $$SubtasksTableCreateCompanionBuilder,
      $$SubtasksTableUpdateCompanionBuilder,
      (SubtaskRecord, $$SubtasksTableReferences),
      SubtaskRecord,
      PrefetchHooks Function({bool ownerId, bool taskId})
    >;
typedef $$ChecklistItemsTableCreateCompanionBuilder =
    ChecklistItemsCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String id,
      required String ownerId,
      required String taskId,
      required String content,
      Value<bool> done,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$ChecklistItemsTableUpdateCompanionBuilder =
    ChecklistItemsCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> id,
      Value<String> ownerId,
      Value<String> taskId,
      Value<String> content,
      Value<bool> done,
      Value<int> position,
      Value<int> rowid,
    });

final class $$ChecklistItemsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $ChecklistItemsTable,
          ChecklistItemRecord
        > {
  $$ChecklistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('checklist_item__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _taskIdTable(_$LocalDatabase db) =>
      db.tasks.createAlias('checklist_item__task_id__task__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChecklistItemsTableFilterComposer
    extends Composer<_$LocalDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ChecklistItemsTable,
          ChecklistItemRecord,
          $$ChecklistItemsTableFilterComposer,
          $$ChecklistItemsTableOrderingComposer,
          $$ChecklistItemsTableAnnotationComposer,
          $$ChecklistItemsTableCreateCompanionBuilder,
          $$ChecklistItemsTableUpdateCompanionBuilder,
          (ChecklistItemRecord, $$ChecklistItemsTableReferences),
          ChecklistItemRecord,
          PrefetchHooks Function({bool ownerId, bool taskId})
        > {
  $$ChecklistItemsTableTableManager(
    _$LocalDatabase db,
    $ChecklistItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecklistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecklistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistItemsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                content: content,
                done: done,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String taskId,
                required String content,
                Value<bool> done = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistItemsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                content: content,
                done: done,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChecklistItemsTable, ChecklistItemRecord>(table),
                  $$ChecklistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, taskId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$ChecklistItemsTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$ChecklistItemsTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$ChecklistItemsTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$ChecklistItemsTableReferences
                            ._taskIdTable(db)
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

typedef $$ChecklistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ChecklistItemsTable,
      ChecklistItemRecord,
      $$ChecklistItemsTableFilterComposer,
      $$ChecklistItemsTableOrderingComposer,
      $$ChecklistItemsTableAnnotationComposer,
      $$ChecklistItemsTableCreateCompanionBuilder,
      $$ChecklistItemsTableUpdateCompanionBuilder,
      (ChecklistItemRecord, $$ChecklistItemsTableReferences),
      ChecklistItemRecord,
      PrefetchHooks Function({bool ownerId, bool taskId})
    >;
typedef $$ContextsTableCreateCompanionBuilder = ContextsCompanion Function({
  required DateTime updatedAt,
  Value<int> version,
  Value<bool> deleted,
  required String id,
  required String ownerId,
  required String name,
  Value<int> rowid,
});
typedef $$ContextsTableUpdateCompanionBuilder = ContextsCompanion Function({
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<bool> deleted,
  Value<String> id,
  Value<String> ownerId,
  Value<String> name,
  Value<int> rowid,
});

final class $$ContextsTableReferences
    extends BaseReferences<_$LocalDatabase, $ContextsTable, ContextRecord> {
  $$ContextsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('context__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TaskContextsTable, List<TaskContextRecord>>
  _taskContextsRefsTable(_$LocalDatabase db) => MultiTypedResultKey.fromTable(
    db.taskContexts,
    aliasName: 'context__id__task_context__context_id',
  );

  $$TaskContextsTableProcessedTableManager get taskContextsRefs {
    final manager = $$TaskContextsTableTableManager(
      $_db,
      $_db.taskContexts,
    ).filter((f) => f.contextId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContextsTableFilterComposer
    extends Composer<_$LocalDatabase, $ContextsTable> {
  $$ContextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> taskContextsRefs(
    Expression<bool> Function($$TaskContextsTableFilterComposer f) f,
  ) {
    final $$TaskContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskContexts,
      getReferencedColumn: (t) => t.contextId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskContextsTableFilterComposer(
            $db: $db,
            $table: $db.taskContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContextsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ContextsTable> {
  $$ContextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContextsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ContextsTable> {
  $$ContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> taskContextsRefs<T extends Object>(
    Expression<T> Function($$TaskContextsTableAnnotationComposer a) f,
  ) {
    final $$TaskContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskContexts,
      getReferencedColumn: (t) => t.contextId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContextsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ContextsTable,
          ContextRecord,
          $$ContextsTableFilterComposer,
          $$ContextsTableOrderingComposer,
          $$ContextsTableAnnotationComposer,
          $$ContextsTableCreateCompanionBuilder,
          $$ContextsTableUpdateCompanionBuilder,
          (ContextRecord, $$ContextsTableReferences),
          ContextRecord,
          PrefetchHooks Function({bool ownerId, bool taskContextsRefs})
        > {
  $$ContextsTableTableManager(_$LocalDatabase db, $ContextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContextsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => ContextsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContextsTable, ContextRecord>(table),
                  $$ContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, taskContextsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (taskContextsRefs) db.taskContexts],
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$ContextsTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$ContextsTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (taskContextsRefs)
                    await $_getPrefetchedDataByColumns<
                      ContextRecord,
                      $ContextsTable,
                      TaskContextRecord,
                      $TaskContextsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ContextsTableReferences
                          ._taskContextsRefsTable(db),
                      managerFromTypedResult: (p0) => $$ContextsTableReferences(
                        db,
                        table,
                        p0,
                      ).taskContextsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'context_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ContextsTable,
      ContextRecord,
      $$ContextsTableFilterComposer,
      $$ContextsTableOrderingComposer,
      $$ContextsTableAnnotationComposer,
      $$ContextsTableCreateCompanionBuilder,
      $$ContextsTableUpdateCompanionBuilder,
      (ContextRecord, $$ContextsTableReferences),
      ContextRecord,
      PrefetchHooks Function({bool ownerId, bool taskContextsRefs})
    >;
typedef $$TaskContextsTableCreateCompanionBuilder =
    TaskContextsCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String taskId,
      required String contextId,
      required String ownerId,
      Value<int> rowid,
    });
typedef $$TaskContextsTableUpdateCompanionBuilder =
    TaskContextsCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> taskId,
      Value<String> contextId,
      Value<String> ownerId,
      Value<int> rowid,
    });

final class $$TaskContextsTableReferences
    extends
        BaseReferences<_$LocalDatabase, $TaskContextsTable, TaskContextRecord> {
  $$TaskContextsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _taskIdTable(_$LocalDatabase db) =>
      db.tasks.createAlias('task_context__task_id__task__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContextsTable _contextIdTable(_$LocalDatabase db) =>
      db.contexts.createAlias('task_context__context_id__context__id');

  $$ContextsTableProcessedTableManager get contextId {
    final $_column = $_itemColumn<String>('context_id')!;

    final manager = $$ContextsTableTableManager(
      $_db,
      $_db.contexts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contextIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('task_context__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaskContextsTableFilterComposer
    extends Composer<_$LocalDatabase, $TaskContextsTable> {
  $$TaskContextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContextsTableFilterComposer get contextId {
    final $$ContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contextId,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableFilterComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskContextsTableOrderingComposer
    extends Composer<_$LocalDatabase, $TaskContextsTable> {
  $$TaskContextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContextsTableOrderingComposer get contextId {
    final $$ContextsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contextId,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableOrderingComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskContextsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $TaskContextsTable> {
  $$TaskContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContextsTableAnnotationComposer get contextId {
    final $$ContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contextId,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskContextsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $TaskContextsTable,
          TaskContextRecord,
          $$TaskContextsTableFilterComposer,
          $$TaskContextsTableOrderingComposer,
          $$TaskContextsTableAnnotationComposer,
          $$TaskContextsTableCreateCompanionBuilder,
          $$TaskContextsTableUpdateCompanionBuilder,
          (TaskContextRecord, $$TaskContextsTableReferences),
          TaskContextRecord,
          PrefetchHooks Function({bool taskId, bool contextId, bool ownerId})
        > {
  $$TaskContextsTableTableManager(_$LocalDatabase db, $TaskContextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> contextId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskContextsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                taskId: taskId,
                contextId: contextId,
                ownerId: ownerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String taskId,
                required String contextId,
                required String ownerId,
                Value<int> rowid = const Value.absent(),
              }) => TaskContextsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                taskId: taskId,
                contextId: contextId,
                ownerId: ownerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskContextsTable, TaskContextRecord>(table),
                  $$TaskContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({taskId = false, contextId = false, ownerId = false}) {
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
                        if (taskId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.taskId,
                            referencedTable: $$TaskContextsTableReferences
                                ._taskIdTable(db),
                            referencedColumn: $$TaskContextsTableReferences
                                ._taskIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (contextId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.contextId,
                            referencedTable: $$TaskContextsTableReferences
                                ._contextIdTable(db),
                            referencedColumn: $$TaskContextsTableReferences
                                ._contextIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (ownerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ownerId,
                            referencedTable: $$TaskContextsTableReferences
                                ._ownerIdTable(db),
                            referencedColumn: $$TaskContextsTableReferences
                                ._ownerIdTable(db)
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

typedef $$TaskContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $TaskContextsTable,
      TaskContextRecord,
      $$TaskContextsTableFilterComposer,
      $$TaskContextsTableOrderingComposer,
      $$TaskContextsTableAnnotationComposer,
      $$TaskContextsTableCreateCompanionBuilder,
      $$TaskContextsTableUpdateCompanionBuilder,
      (TaskContextRecord, $$TaskContextsTableReferences),
      TaskContextRecord,
      PrefetchHooks Function({bool taskId, bool contextId, bool ownerId})
    >;
typedef $$InboxItemsTableCreateCompanionBuilder = InboxItemsCompanion Function({
  required DateTime updatedAt,
  Value<int> version,
  Value<bool> deleted,
  required String id,
  required String ownerId,
  required String content,
  required DateTime capturedOn,
  Value<bool> processed,
  Value<int> rowid,
});
typedef $$InboxItemsTableUpdateCompanionBuilder = InboxItemsCompanion Function({
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<bool> deleted,
  Value<String> id,
  Value<String> ownerId,
  Value<String> content,
  Value<DateTime> capturedOn,
  Value<bool> processed,
  Value<int> rowid,
});

final class $$InboxItemsTableReferences
    extends BaseReferences<_$LocalDatabase, $InboxItemsTable, InboxItemRecord> {
  $$InboxItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) =>
      db.userAccounts.createAlias('inbox_item__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InboxItemsTableFilterComposer
    extends Composer<_$LocalDatabase, $InboxItemsTable> {
  $$InboxItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get capturedOn =>
      $composableBuilder(
        column: $table.capturedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get processed => $composableBuilder(
    column: $table.processed,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxItemsTableOrderingComposer
    extends Composer<_$LocalDatabase, $InboxItemsTable> {
  $$InboxItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get capturedOn => $composableBuilder(
    column: $table.capturedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get processed => $composableBuilder(
    column: $table.processed,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxItemsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $InboxItemsTable> {
  $$InboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get capturedOn =>
      $composableBuilder(
        column: $table.capturedOn,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get processed =>
      $composableBuilder(column: $table.processed, builder: (column) => column);

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxItemsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $InboxItemsTable,
          InboxItemRecord,
          $$InboxItemsTableFilterComposer,
          $$InboxItemsTableOrderingComposer,
          $$InboxItemsTableAnnotationComposer,
          $$InboxItemsTableCreateCompanionBuilder,
          $$InboxItemsTableUpdateCompanionBuilder,
          (InboxItemRecord, $$InboxItemsTableReferences),
          InboxItemRecord,
          PrefetchHooks Function({bool ownerId})
        > {
  $$InboxItemsTableTableManager(_$LocalDatabase db, $InboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> capturedOn = const Value.absent(),
                Value<bool> processed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxItemsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                content: content,
                capturedOn: capturedOn,
                processed: processed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String content,
                required DateTime capturedOn,
                Value<bool> processed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxItemsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                content: content,
                capturedOn: capturedOn,
                processed: processed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InboxItemsTable, InboxItemRecord>(table),
                  $$InboxItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$InboxItemsTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$InboxItemsTableReferences
                            ._ownerIdTable(db)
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

typedef $$InboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $InboxItemsTable,
      InboxItemRecord,
      $$InboxItemsTableFilterComposer,
      $$InboxItemsTableOrderingComposer,
      $$InboxItemsTableAnnotationComposer,
      $$InboxItemsTableCreateCompanionBuilder,
      $$InboxItemsTableUpdateCompanionBuilder,
      (InboxItemRecord, $$InboxItemsTableReferences),
      InboxItemRecord,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $$DeadlineRepresentationsTableCreateCompanionBuilder =
    DeadlineRepresentationsCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String id,
      required String ownerId,
      required String taskId,
      required DateTime dueDateTime,
      required String externalId,
      required DateTime lastSynchronized,
      Value<int> rowid,
    });
typedef $$DeadlineRepresentationsTableUpdateCompanionBuilder =
    DeadlineRepresentationsCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> id,
      Value<String> ownerId,
      Value<String> taskId,
      Value<DateTime> dueDateTime,
      Value<String> externalId,
      Value<DateTime> lastSynchronized,
      Value<int> rowid,
    });

final class $$DeadlineRepresentationsTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $DeadlineRepresentationsTable,
          DeadlineRepresentationRecord
        > {
  $$DeadlineRepresentationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) => db.userAccounts
      .createAlias('deadline_representation__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _taskIdTable(_$LocalDatabase db) =>
      db.tasks.createAlias('deadline_representation__task_id__task__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeadlineRepresentationsTableFilterComposer
    extends Composer<_$LocalDatabase, $DeadlineRepresentationsTable> {
  $$DeadlineRepresentationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get dueDateTime =>
      $composableBuilder(
        column: $table.dueDateTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get lastSynchronized => $composableBuilder(
    column: $table.lastSynchronized,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeadlineRepresentationsTableOrderingComposer
    extends Composer<_$LocalDatabase, $DeadlineRepresentationsTable> {
  $$DeadlineRepresentationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDateTime => $composableBuilder(
    column: $table.dueDateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSynchronized => $composableBuilder(
    column: $table.lastSynchronized,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeadlineRepresentationsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $DeadlineRepresentationsTable> {
  $$DeadlineRepresentationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get dueDateTime =>
      $composableBuilder(
        column: $table.dueDateTime,
        builder: (column) => column,
      );

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get lastSynchronized =>
      $composableBuilder(
        column: $table.lastSynchronized,
        builder: (column) => column,
      );

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeadlineRepresentationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $DeadlineRepresentationsTable,
          DeadlineRepresentationRecord,
          $$DeadlineRepresentationsTableFilterComposer,
          $$DeadlineRepresentationsTableOrderingComposer,
          $$DeadlineRepresentationsTableAnnotationComposer,
          $$DeadlineRepresentationsTableCreateCompanionBuilder,
          $$DeadlineRepresentationsTableUpdateCompanionBuilder,
          (
            DeadlineRepresentationRecord,
            $$DeadlineRepresentationsTableReferences,
          ),
          DeadlineRepresentationRecord,
          PrefetchHooks Function({bool ownerId, bool taskId})
        > {
  $$DeadlineRepresentationsTableTableManager(
    _$LocalDatabase db,
    $DeadlineRepresentationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeadlineRepresentationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DeadlineRepresentationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DeadlineRepresentationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<DateTime> dueDateTime = const Value.absent(),
                Value<String> externalId = const Value.absent(),
                Value<DateTime> lastSynchronized = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeadlineRepresentationsCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                dueDateTime: dueDateTime,
                externalId: externalId,
                lastSynchronized: lastSynchronized,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String taskId,
                required DateTime dueDateTime,
                required String externalId,
                required DateTime lastSynchronized,
                Value<int> rowid = const Value.absent(),
              }) => DeadlineRepresentationsCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                dueDateTime: dueDateTime,
                externalId: externalId,
                lastSynchronized: lastSynchronized,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DeadlineRepresentationsTable,
                    DeadlineRepresentationRecord
                  >(table),
                  $$DeadlineRepresentationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, taskId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable:
                            $$DeadlineRepresentationsTableReferences
                                ._ownerIdTable(db),
                        referencedColumn:
                            $$DeadlineRepresentationsTableReferences
                                ._ownerIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable:
                            $$DeadlineRepresentationsTableReferences
                                ._taskIdTable(db),
                        referencedColumn:
                            $$DeadlineRepresentationsTableReferences
                                ._taskIdTable(db)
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

typedef $$DeadlineRepresentationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $DeadlineRepresentationsTable,
      DeadlineRepresentationRecord,
      $$DeadlineRepresentationsTableFilterComposer,
      $$DeadlineRepresentationsTableOrderingComposer,
      $$DeadlineRepresentationsTableAnnotationComposer,
      $$DeadlineRepresentationsTableCreateCompanionBuilder,
      $$DeadlineRepresentationsTableUpdateCompanionBuilder,
      (DeadlineRepresentationRecord, $$DeadlineRepresentationsTableReferences),
      DeadlineRepresentationRecord,
      PrefetchHooks Function({bool ownerId, bool taskId})
    >;
typedef $$TimeSpentEntriesTableCreateCompanionBuilder =
    TimeSpentEntriesCompanion Function({
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      required String id,
      required String ownerId,
      required String taskId,
      required DateTime date,
      required int durationMinutes,
      Value<int> rowid,
    });
typedef $$TimeSpentEntriesTableUpdateCompanionBuilder =
    TimeSpentEntriesCompanion Function({
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<String> id,
      Value<String> ownerId,
      Value<String> taskId,
      Value<DateTime> date,
      Value<int> durationMinutes,
      Value<int> rowid,
    });

final class $$TimeSpentEntriesTableReferences
    extends
        BaseReferences<
          _$LocalDatabase,
          $TimeSpentEntriesTable,
          TimeSpentEntryRecord
        > {
  $$TimeSpentEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserAccountsTable _ownerIdTable(_$LocalDatabase db) => db.userAccounts
      .createAlias('time_spent_entry__owner_id__user_account__id');

  $$UserAccountsTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$UserAccountsTableTableManager(
      $_db,
      $_db.userAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _taskIdTable(_$LocalDatabase db) =>
      db.tasks.createAlias('time_spent_entry__task_id__task__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TimeSpentEntriesTableFilterComposer
    extends Composer<_$LocalDatabase, $TimeSpentEntriesTable> {
  $$TimeSpentEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  $$UserAccountsTableFilterComposer get ownerId {
    final $$UserAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableFilterComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeSpentEntriesTableOrderingComposer
    extends Composer<_$LocalDatabase, $TimeSpentEntriesTable> {
  $$TimeSpentEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserAccountsTableOrderingComposer get ownerId {
    final $$UserAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeSpentEntriesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $TimeSpentEntriesTable> {
  $$TimeSpentEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  $$UserAccountsTableAnnotationComposer get ownerId {
    final $$UserAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.userAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.userAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeSpentEntriesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $TimeSpentEntriesTable,
          TimeSpentEntryRecord,
          $$TimeSpentEntriesTableFilterComposer,
          $$TimeSpentEntriesTableOrderingComposer,
          $$TimeSpentEntriesTableAnnotationComposer,
          $$TimeSpentEntriesTableCreateCompanionBuilder,
          $$TimeSpentEntriesTableUpdateCompanionBuilder,
          (TimeSpentEntryRecord, $$TimeSpentEntriesTableReferences),
          TimeSpentEntryRecord,
          PrefetchHooks Function({bool ownerId, bool taskId})
        > {
  $$TimeSpentEntriesTableTableManager(
    _$LocalDatabase db,
    $TimeSpentEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimeSpentEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimeSpentEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimeSpentEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimeSpentEntriesCompanion(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                date: date,
                durationMinutes: durationMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String id,
                required String ownerId,
                required String taskId,
                required DateTime date,
                required int durationMinutes,
                Value<int> rowid = const Value.absent(),
              }) => TimeSpentEntriesCompanion.insert(
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                id: id,
                ownerId: ownerId,
                taskId: taskId,
                date: date,
                durationMinutes: durationMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimeSpentEntriesTable, TimeSpentEntryRecord>(
                    table,
                  ),
                  $$TimeSpentEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, taskId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$TimeSpentEntriesTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$TimeSpentEntriesTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$TimeSpentEntriesTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$TimeSpentEntriesTableReferences
                            ._taskIdTable(db)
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

typedef $$TimeSpentEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $TimeSpentEntriesTable,
      TimeSpentEntryRecord,
      $$TimeSpentEntriesTableFilterComposer,
      $$TimeSpentEntriesTableOrderingComposer,
      $$TimeSpentEntriesTableAnnotationComposer,
      $$TimeSpentEntriesTableCreateCompanionBuilder,
      $$TimeSpentEntriesTableUpdateCompanionBuilder,
      (TimeSpentEntryRecord, $$TimeSpentEntriesTableReferences),
      TimeSpentEntryRecord,
      PrefetchHooks Function({bool ownerId, bool taskId})
    >;
typedef $$AppointmentsTableCreateCompanionBuilder =
    AppointmentsCompanion Function({
      required String id,
      required String ownerId,
      Value<String?> externalId,
      Value<String?> calendarId,
      required String title,
      required DateTime start,
      required DateTime end,
      Value<String?> location,
      Value<String?> notes,
      Value<bool> pendingChange,
      Value<bool> deleted,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppointmentsTableUpdateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String?> externalId,
      Value<String?> calendarId,
      Value<String> title,
      Value<DateTime> start,
      Value<DateTime> end,
      Value<String?> location,
      Value<String?> notes,
      Value<bool> pendingChange,
      Value<bool> deleted,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppointmentsTableFilterComposer
    extends Composer<_$LocalDatabase, $AppointmentsTable> {
  $$AppointmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get start =>
      $composableBuilder(
        column: $table.start,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get end =>
      $composableBuilder(
        column: $table.end,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingChange => $composableBuilder(
    column: $table.pendingChange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$AppointmentsTableOrderingComposer
    extends Composer<_$LocalDatabase, $AppointmentsTable> {
  $$AppointmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingChange => $composableBuilder(
    column: $table.pendingChange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppointmentsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $AppointmentsTable> {
  $$AppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get pendingChange => $composableBuilder(
    column: $table.pendingChange,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppointmentsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AppointmentsTable,
          AppointmentRecord,
          $$AppointmentsTableFilterComposer,
          $$AppointmentsTableOrderingComposer,
          $$AppointmentsTableAnnotationComposer,
          $$AppointmentsTableCreateCompanionBuilder,
          $$AppointmentsTableUpdateCompanionBuilder,
          (
            AppointmentRecord,
            BaseReferences<
              _$LocalDatabase,
              $AppointmentsTable,
              AppointmentRecord
            >,
          ),
          AppointmentRecord,
          PrefetchHooks Function()
        > {
  $$AppointmentsTableTableManager(_$LocalDatabase db, $AppointmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<String?> calendarId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> start = const Value.absent(),
                Value<DateTime> end = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> pendingChange = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppointmentsCompanion(
                id: id,
                ownerId: ownerId,
                externalId: externalId,
                calendarId: calendarId,
                title: title,
                start: start,
                end: end,
                location: location,
                notes: notes,
                pendingChange: pendingChange,
                deleted: deleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                Value<String?> externalId = const Value.absent(),
                Value<String?> calendarId = const Value.absent(),
                required String title,
                required DateTime start,
                required DateTime end,
                Value<String?> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> pendingChange = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppointmentsCompanion.insert(
                id: id,
                ownerId: ownerId,
                externalId: externalId,
                calendarId: calendarId,
                title: title,
                start: start,
                end: end,
                location: location,
                notes: notes,
                pendingChange: pendingChange,
                deleted: deleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppointmentsTable, AppointmentRecord>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $AppointmentsTable,
                    AppointmentRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AppointmentsTable,
      AppointmentRecord,
      $$AppointmentsTableFilterComposer,
      $$AppointmentsTableOrderingComposer,
      $$AppointmentsTableAnnotationComposer,
      $$AppointmentsTableCreateCompanionBuilder,
      $$AppointmentsTableUpdateCompanionBuilder,
      (
        AppointmentRecord,
        BaseReferences<_$LocalDatabase, $AppointmentsTable, AppointmentRecord>,
      ),
      AppointmentRecord,
      PrefetchHooks Function()
    >;
typedef $$ChangeLogRowsTableCreateCompanionBuilder =
    ChangeLogRowsCompanion Function({
      Value<int> seq,
      required String changeId,
      required String changedTable,
      required String recordId,
      required String operation,
      required String payload,
      required int baseVersion,
      required DateTime createdAt,
    });
typedef $$ChangeLogRowsTableUpdateCompanionBuilder =
    ChangeLogRowsCompanion Function({
      Value<int> seq,
      Value<String> changeId,
      Value<String> changedTable,
      Value<String> recordId,
      Value<String> operation,
      Value<String> payload,
      Value<int> baseVersion,
      Value<DateTime> createdAt,
    });

class $$ChangeLogRowsTableFilterComposer
    extends Composer<_$LocalDatabase, $ChangeLogRowsTable> {
  $$ChangeLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedTable => $composableBuilder(
    column: $table.changedTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ChangeLogRowsTableOrderingComposer
    extends Composer<_$LocalDatabase, $ChangeLogRowsTable> {
  $$ChangeLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedTable => $composableBuilder(
    column: $table.changedTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChangeLogRowsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ChangeLogRowsTable> {
  $$ChangeLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<String> get changedTable => $composableBuilder(
    column: $table.changedTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChangeLogRowsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ChangeLogRowsTable,
          ChangeLogRow,
          $$ChangeLogRowsTableFilterComposer,
          $$ChangeLogRowsTableOrderingComposer,
          $$ChangeLogRowsTableAnnotationComposer,
          $$ChangeLogRowsTableCreateCompanionBuilder,
          $$ChangeLogRowsTableUpdateCompanionBuilder,
          (
            ChangeLogRow,
            BaseReferences<_$LocalDatabase, $ChangeLogRowsTable, ChangeLogRow>,
          ),
          ChangeLogRow,
          PrefetchHooks Function()
        > {
  $$ChangeLogRowsTableTableManager(
    _$LocalDatabase db,
    $ChangeLogRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChangeLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChangeLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChangeLogRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> changeId = const Value.absent(),
                Value<String> changedTable = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChangeLogRowsCompanion(
                seq: seq,
                changeId: changeId,
                changedTable: changedTable,
                recordId: recordId,
                operation: operation,
                payload: payload,
                baseVersion: baseVersion,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String changeId,
                required String changedTable,
                required String recordId,
                required String operation,
                required String payload,
                required int baseVersion,
                required DateTime createdAt,
              }) => ChangeLogRowsCompanion.insert(
                seq: seq,
                changeId: changeId,
                changedTable: changedTable,
                recordId: recordId,
                operation: operation,
                payload: payload,
                baseVersion: baseVersion,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChangeLogRowsTable, ChangeLogRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $ChangeLogRowsTable,
                    ChangeLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChangeLogRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ChangeLogRowsTable,
      ChangeLogRow,
      $$ChangeLogRowsTableFilterComposer,
      $$ChangeLogRowsTableOrderingComposer,
      $$ChangeLogRowsTableAnnotationComposer,
      $$ChangeLogRowsTableCreateCompanionBuilder,
      $$ChangeLogRowsTableUpdateCompanionBuilder,
      (
        ChangeLogRow,
        BaseReferences<_$LocalDatabase, $ChangeLogRowsTable, ChangeLogRow>,
      ),
      ChangeLogRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  Value<int> id,
  Value<int> lastServerVersion,
  Value<DateTime?> lastSyncAt,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<int> id,
  Value<int> lastServerVersion,
  Value<DateTime?> lastSyncAt,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$LocalDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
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

  ColumnFilters<int> get lastServerVersion => $composableBuilder(
    column: $table.lastServerVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get lastSyncAt =>
      $composableBuilder(
        column: $table.lastSyncAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$LocalDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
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

  ColumnOrderings<int> get lastServerVersion => $composableBuilder(
    column: $table.lastServerVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastServerVersion => $composableBuilder(
    column: $table.lastServerVersion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get lastSyncAt =>
      $composableBuilder(
        column: $table.lastSyncAt,
        builder: (column) => column,
      );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SyncStatesTable,
          SyncStateRecord,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncStateRecord,
            BaseReferences<_$LocalDatabase, $SyncStatesTable, SyncStateRecord>,
          ),
          SyncStateRecord,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$LocalDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastServerVersion = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
              }) => SyncStatesCompanion(
                id: id,
                lastServerVersion: lastServerVersion,
                lastSyncAt: lastSyncAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastServerVersion = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                id: id,
                lastServerVersion: lastServerVersion,
                lastSyncAt: lastSyncAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStatesTable, SyncStateRecord>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $SyncStatesTable,
                    SyncStateRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SyncStatesTable,
      SyncStateRecord,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (
        SyncStateRecord,
        BaseReferences<_$LocalDatabase, $SyncStatesTable, SyncStateRecord>,
      ),
      SyncStateRecord,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$UserAccountsTableTableManager get userAccounts =>
      $$UserAccountsTableTableManager(_db, _db.userAccounts);
  $$MissionStatementsTableTableManager get missionStatements =>
      $$MissionStatementsTableTableManager(_db, _db.missionStatements);
  $$MissionStatementVersionsTableTableManager get missionStatementVersions =>
      $$MissionStatementVersionsTableTableManager(
        _db,
        _db.missionStatementVersions,
      );
  $$FocusAreasTableTableManager get focusAreas =>
      $$FocusAreasTableTableManager(_db, _db.focusAreas);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$SubtasksTableTableManager get subtasks =>
      $$SubtasksTableTableManager(_db, _db.subtasks);
  $$ChecklistItemsTableTableManager get checklistItems =>
      $$ChecklistItemsTableTableManager(_db, _db.checklistItems);
  $$ContextsTableTableManager get contexts =>
      $$ContextsTableTableManager(_db, _db.contexts);
  $$TaskContextsTableTableManager get taskContexts =>
      $$TaskContextsTableTableManager(_db, _db.taskContexts);
  $$InboxItemsTableTableManager get inboxItems =>
      $$InboxItemsTableTableManager(_db, _db.inboxItems);
  $$DeadlineRepresentationsTableTableManager get deadlineRepresentations =>
      $$DeadlineRepresentationsTableTableManager(
        _db,
        _db.deadlineRepresentations,
      );
  $$TimeSpentEntriesTableTableManager get timeSpentEntries =>
      $$TimeSpentEntriesTableTableManager(_db, _db.timeSpentEntries);
  $$AppointmentsTableTableManager get appointments =>
      $$AppointmentsTableTableManager(_db, _db.appointments);
  $$ChangeLogRowsTableTableManager get changeLogRows =>
      $$ChangeLogRowsTableTableManager(_db, _db.changeLogRows);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
}
