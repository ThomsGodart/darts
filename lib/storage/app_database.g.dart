// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, StoredSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _inAccountMeta = const VerificationMeta(
    'inAccount',
  );
  @override
  late final GeneratedColumn<bool> inAccount = GeneratedColumn<bool>(
    'in_account',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_account" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fromFriendMeta = const VerificationMeta(
    'fromFriend',
  );
  @override
  late final GeneratedColumn<bool> fromFriend = GeneratedColumn<bool>(
    'from_friend',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_friend" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ownerAccountMeta = const VerificationMeta(
    'ownerAccount',
  );
  @override
  late final GeneratedColumn<String> ownerAccount = GeneratedColumn<String>(
    'owner_account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    uid,
    dirty,
    inAccount,
    fromFriend,
    ownerAccount,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('in_account')) {
      context.handle(
        _inAccountMeta,
        inAccount.isAcceptableOrUnknown(data['in_account']!, _inAccountMeta),
      );
    }
    if (data.containsKey('from_friend')) {
      context.handle(
        _fromFriendMeta,
        fromFriend.isAcceptableOrUnknown(data['from_friend']!, _fromFriendMeta),
      );
    }
    if (data.containsKey('owner_account')) {
      context.handle(
        _ownerAccountMeta,
        ownerAccount.isAcceptableOrUnknown(
          data['owner_account']!,
          _ownerAccountMeta,
        ),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      inAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_account'],
      )!,
      fromFriend: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}from_friend'],
      )!,
      ownerAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_account'],
      ),
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class StoredSession extends DataClass implements Insertable<StoredSession> {
  final int id;
  final DateTime createdAt;

  /// The session's id on every device of an account. Every row has one;
  /// the column is nullable only so that migration 5 could add it.
  final String? uid;

  /// Changed since it was last pushed to an account.
  final bool dirty;

  /// Held by the signed-in account: pushed to it, or pulled from it. A
  /// session played before signing in stays on the device only.
  final bool inAccount;

  /// Recorded by a friend: read-only, never pushed from here (docs/adr/0012).
  final bool fromFriend;

  /// The friend's account that recorded it; null for my own sessions.
  final String? ownerAccount;

  /// A friend's session I hid from my history and stats.
  final bool hidden;
  const StoredSession({
    required this.id,
    required this.createdAt,
    this.uid,
    required this.dirty,
    required this.inAccount,
    required this.fromFriend,
    this.ownerAccount,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || uid != null) {
      map['uid'] = Variable<String>(uid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['in_account'] = Variable<bool>(inAccount);
    map['from_friend'] = Variable<bool>(fromFriend);
    if (!nullToAbsent || ownerAccount != null) {
      map['owner_account'] = Variable<String>(ownerAccount);
    }
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      uid: uid == null && nullToAbsent ? const Value.absent() : Value(uid),
      dirty: Value(dirty),
      inAccount: Value(inAccount),
      fromFriend: Value(fromFriend),
      ownerAccount: ownerAccount == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerAccount),
      hidden: Value(hidden),
    );
  }

  factory StoredSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredSession(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      uid: serializer.fromJson<String?>(json['uid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      inAccount: serializer.fromJson<bool>(json['inAccount']),
      fromFriend: serializer.fromJson<bool>(json['fromFriend']),
      ownerAccount: serializer.fromJson<String?>(json['ownerAccount']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'uid': serializer.toJson<String?>(uid),
      'dirty': serializer.toJson<bool>(dirty),
      'inAccount': serializer.toJson<bool>(inAccount),
      'fromFriend': serializer.toJson<bool>(fromFriend),
      'ownerAccount': serializer.toJson<String?>(ownerAccount),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  StoredSession copyWith({
    int? id,
    DateTime? createdAt,
    Value<String?> uid = const Value.absent(),
    bool? dirty,
    bool? inAccount,
    bool? fromFriend,
    Value<String?> ownerAccount = const Value.absent(),
    bool? hidden,
  }) => StoredSession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    uid: uid.present ? uid.value : this.uid,
    dirty: dirty ?? this.dirty,
    inAccount: inAccount ?? this.inAccount,
    fromFriend: fromFriend ?? this.fromFriend,
    ownerAccount: ownerAccount.present ? ownerAccount.value : this.ownerAccount,
    hidden: hidden ?? this.hidden,
  );
  StoredSession copyWithCompanion(SessionsCompanion data) {
    return StoredSession(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      uid: data.uid.present ? data.uid.value : this.uid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      inAccount: data.inAccount.present ? data.inAccount.value : this.inAccount,
      fromFriend: data.fromFriend.present
          ? data.fromFriend.value
          : this.fromFriend,
      ownerAccount: data.ownerAccount.present
          ? data.ownerAccount.value
          : this.ownerAccount,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredSession(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('uid: $uid, ')
          ..write('dirty: $dirty, ')
          ..write('inAccount: $inAccount, ')
          ..write('fromFriend: $fromFriend, ')
          ..write('ownerAccount: $ownerAccount, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    uid,
    dirty,
    inAccount,
    fromFriend,
    ownerAccount,
    hidden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredSession &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.uid == this.uid &&
          other.dirty == this.dirty &&
          other.inAccount == this.inAccount &&
          other.fromFriend == this.fromFriend &&
          other.ownerAccount == this.ownerAccount &&
          other.hidden == this.hidden);
}

class SessionsCompanion extends UpdateCompanion<StoredSession> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<String?> uid;
  final Value<bool> dirty;
  final Value<bool> inAccount;
  final Value<bool> fromFriend;
  final Value<String?> ownerAccount;
  final Value<bool> hidden;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.uid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.inAccount = const Value.absent(),
    this.fromFriend = const Value.absent(),
    this.ownerAccount = const Value.absent(),
    this.hidden = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.uid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.inAccount = const Value.absent(),
    this.fromFriend = const Value.absent(),
    this.ownerAccount = const Value.absent(),
    this.hidden = const Value.absent(),
  });
  static Insertable<StoredSession> custom({
    Expression<int>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? uid,
    Expression<bool>? dirty,
    Expression<bool>? inAccount,
    Expression<bool>? fromFriend,
    Expression<String>? ownerAccount,
    Expression<bool>? hidden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (uid != null) 'uid': uid,
      if (dirty != null) 'dirty': dirty,
      if (inAccount != null) 'in_account': inAccount,
      if (fromFriend != null) 'from_friend': fromFriend,
      if (ownerAccount != null) 'owner_account': ownerAccount,
      if (hidden != null) 'hidden': hidden,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? createdAt,
    Value<String?>? uid,
    Value<bool>? dirty,
    Value<bool>? inAccount,
    Value<bool>? fromFriend,
    Value<String?>? ownerAccount,
    Value<bool>? hidden,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      uid: uid ?? this.uid,
      dirty: dirty ?? this.dirty,
      inAccount: inAccount ?? this.inAccount,
      fromFriend: fromFriend ?? this.fromFriend,
      ownerAccount: ownerAccount ?? this.ownerAccount,
      hidden: hidden ?? this.hidden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (inAccount.present) {
      map['in_account'] = Variable<bool>(inAccount.value);
    }
    if (fromFriend.present) {
      map['from_friend'] = Variable<bool>(fromFriend.value);
    }
    if (ownerAccount.present) {
      map['owner_account'] = Variable<String>(ownerAccount.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('uid: $uid, ')
          ..write('dirty: $dirty, ')
          ..write('inAccount: $inAccount, ')
          ..write('fromFriend: $fromFriend, ')
          ..write('ownerAccount: $ownerAccount, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }
}

class $SessionEventsTable extends SessionEvents
    with TableInfo<$SessionEventsTable, StoredEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    seq,
    type,
    payload,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, seq};
  @override
  StoredEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredEvent(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $SessionEventsTable createAlias(String alias) {
    return $SessionEventsTable(attachedDatabase, alias);
  }
}

class StoredEvent extends DataClass implements Insertable<StoredEvent> {
  final int sessionId;

  /// Position of the event in its session's journal, from 0.
  final int seq;
  final String type;

  /// The event's fields as JSON.
  final String payload;
  final DateTime recordedAt;
  const StoredEvent({
    required this.sessionId,
    required this.seq,
    required this.type,
    required this.payload,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<int>(sessionId);
    map['seq'] = Variable<int>(seq);
    map['type'] = Variable<String>(type);
    map['payload'] = Variable<String>(payload);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  SessionEventsCompanion toCompanion(bool nullToAbsent) {
    return SessionEventsCompanion(
      sessionId: Value(sessionId),
      seq: Value(seq),
      type: Value(type),
      payload: Value(payload),
      recordedAt: Value(recordedAt),
    );
  }

  factory StoredEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredEvent(
      sessionId: serializer.fromJson<int>(json['sessionId']),
      seq: serializer.fromJson<int>(json['seq']),
      type: serializer.fromJson<String>(json['type']),
      payload: serializer.fromJson<String>(json['payload']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<int>(sessionId),
      'seq': serializer.toJson<int>(seq),
      'type': serializer.toJson<String>(type),
      'payload': serializer.toJson<String>(payload),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  StoredEvent copyWith({
    int? sessionId,
    int? seq,
    String? type,
    String? payload,
    DateTime? recordedAt,
  }) => StoredEvent(
    sessionId: sessionId ?? this.sessionId,
    seq: seq ?? this.seq,
    type: type ?? this.type,
    payload: payload ?? this.payload,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  StoredEvent copyWithCompanion(SessionEventsCompanion data) {
    return StoredEvent(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      seq: data.seq.present ? data.seq.value : this.seq,
      type: data.type.present ? data.type.value : this.type,
      payload: data.payload.present ? data.payload.value : this.payload,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredEvent(')
          ..write('sessionId: $sessionId, ')
          ..write('seq: $seq, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, seq, type, payload, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredEvent &&
          other.sessionId == this.sessionId &&
          other.seq == this.seq &&
          other.type == this.type &&
          other.payload == this.payload &&
          other.recordedAt == this.recordedAt);
}

class SessionEventsCompanion extends UpdateCompanion<StoredEvent> {
  final Value<int> sessionId;
  final Value<int> seq;
  final Value<String> type;
  final Value<String> payload;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const SessionEventsCompanion({
    this.sessionId = const Value.absent(),
    this.seq = const Value.absent(),
    this.type = const Value.absent(),
    this.payload = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionEventsCompanion.insert({
    required int sessionId,
    required int seq,
    required String type,
    required String payload,
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       seq = Value(seq),
       type = Value(type),
       payload = Value(payload);
  static Insertable<StoredEvent> custom({
    Expression<int>? sessionId,
    Expression<int>? seq,
    Expression<String>? type,
    Expression<String>? payload,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (seq != null) 'seq': seq,
      if (type != null) 'type': type,
      if (payload != null) 'payload': payload,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionEventsCompanion copyWith({
    Value<int>? sessionId,
    Value<int>? seq,
    Value<String>? type,
    Value<String>? payload,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return SessionEventsCompanion(
      sessionId: sessionId ?? this.sessionId,
      seq: seq ?? this.seq,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionEventsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('seq: $seq, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlayersTable extends Players
    with TableInfo<$PlayersTable, StoredPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _hasPlayedMeta = const VerificationMeta(
    'hasPlayed',
  );
  @override
  late final GeneratedColumn<bool> hasPlayed = GeneratedColumn<bool>(
    'has_played',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_played" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _avatarIconMeta = const VerificationMeta(
    'avatarIcon',
  );
  @override
  late final GeneratedColumn<String> avatarIcon = GeneratedColumn<String>(
    'avatar_icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarColorMeta = const VerificationMeta(
    'avatarColor',
  );
  @override
  late final GeneratedColumn<String> avatarColor = GeneratedColumn<String>(
    'avatar_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _friendAccountMeta = const VerificationMeta(
    'friendAccount',
  );
  @override
  late final GeneratedColumn<String> friendAccount = GeneratedColumn<String>(
    'friend_account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedToMeta = const VerificationMeta(
    'linkedTo',
  );
  @override
  late final GeneratedColumn<String> linkedTo = GeneratedColumn<String>(
    'linked_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    archived,
    hasPlayed,
    uid,
    dirty,
    avatarIcon,
    avatarColor,
    friendAccount,
    linkedTo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredPlayer> instance, {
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
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('has_played')) {
      context.handle(
        _hasPlayedMeta,
        hasPlayed.isAcceptableOrUnknown(data['has_played']!, _hasPlayedMeta),
      );
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('avatar_icon')) {
      context.handle(
        _avatarIconMeta,
        avatarIcon.isAcceptableOrUnknown(data['avatar_icon']!, _avatarIconMeta),
      );
    }
    if (data.containsKey('avatar_color')) {
      context.handle(
        _avatarColorMeta,
        avatarColor.isAcceptableOrUnknown(
          data['avatar_color']!,
          _avatarColorMeta,
        ),
      );
    }
    if (data.containsKey('friend_account')) {
      context.handle(
        _friendAccountMeta,
        friendAccount.isAcceptableOrUnknown(
          data['friend_account']!,
          _friendAccountMeta,
        ),
      );
    }
    if (data.containsKey('linked_to')) {
      context.handle(
        _linkedToMeta,
        linkedTo.isAcceptableOrUnknown(data['linked_to']!, _linkedToMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredPlayer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      hasPlayed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_played'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      avatarIcon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_icon'],
      ),
      avatarColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_color'],
      ),
      friendAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}friend_account'],
      ),
      linkedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_to'],
      ),
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class StoredPlayer extends DataClass implements Insertable<StoredPlayer> {
  final int id;
  final String name;
  final bool archived;
  final bool hasPlayed;

  /// The player's id in journals and on every device of an account. Every
  /// row has one; nullable only so that migration 5 could add it.
  final String? uid;

  /// Changed since it was last pushed to an account.
  final bool dirty;

  /// Ids of the avatar's icon and colour (docs/adr/0013); null: the default
  /// drawn from [uid].
  final String? avatarIcon;
  final String? avatarColor;

  /// The friend's account when this player is a friend; never typed in.
  final String? friendAccount;

  /// The friend this archived player's old games are shown under.
  final String? linkedTo;
  const StoredPlayer({
    required this.id,
    required this.name,
    required this.archived,
    required this.hasPlayed,
    this.uid,
    required this.dirty,
    this.avatarIcon,
    this.avatarColor,
    this.friendAccount,
    this.linkedTo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['archived'] = Variable<bool>(archived);
    map['has_played'] = Variable<bool>(hasPlayed);
    if (!nullToAbsent || uid != null) {
      map['uid'] = Variable<String>(uid);
    }
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || avatarIcon != null) {
      map['avatar_icon'] = Variable<String>(avatarIcon);
    }
    if (!nullToAbsent || avatarColor != null) {
      map['avatar_color'] = Variable<String>(avatarColor);
    }
    if (!nullToAbsent || friendAccount != null) {
      map['friend_account'] = Variable<String>(friendAccount);
    }
    if (!nullToAbsent || linkedTo != null) {
      map['linked_to'] = Variable<String>(linkedTo);
    }
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      name: Value(name),
      archived: Value(archived),
      hasPlayed: Value(hasPlayed),
      uid: uid == null && nullToAbsent ? const Value.absent() : Value(uid),
      dirty: Value(dirty),
      avatarIcon: avatarIcon == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarIcon),
      avatarColor: avatarColor == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarColor),
      friendAccount: friendAccount == null && nullToAbsent
          ? const Value.absent()
          : Value(friendAccount),
      linkedTo: linkedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedTo),
    );
  }

  factory StoredPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredPlayer(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      archived: serializer.fromJson<bool>(json['archived']),
      hasPlayed: serializer.fromJson<bool>(json['hasPlayed']),
      uid: serializer.fromJson<String?>(json['uid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      avatarIcon: serializer.fromJson<String?>(json['avatarIcon']),
      avatarColor: serializer.fromJson<String?>(json['avatarColor']),
      friendAccount: serializer.fromJson<String?>(json['friendAccount']),
      linkedTo: serializer.fromJson<String?>(json['linkedTo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'archived': serializer.toJson<bool>(archived),
      'hasPlayed': serializer.toJson<bool>(hasPlayed),
      'uid': serializer.toJson<String?>(uid),
      'dirty': serializer.toJson<bool>(dirty),
      'avatarIcon': serializer.toJson<String?>(avatarIcon),
      'avatarColor': serializer.toJson<String?>(avatarColor),
      'friendAccount': serializer.toJson<String?>(friendAccount),
      'linkedTo': serializer.toJson<String?>(linkedTo),
    };
  }

  StoredPlayer copyWith({
    int? id,
    String? name,
    bool? archived,
    bool? hasPlayed,
    Value<String?> uid = const Value.absent(),
    bool? dirty,
    Value<String?> avatarIcon = const Value.absent(),
    Value<String?> avatarColor = const Value.absent(),
    Value<String?> friendAccount = const Value.absent(),
    Value<String?> linkedTo = const Value.absent(),
  }) => StoredPlayer(
    id: id ?? this.id,
    name: name ?? this.name,
    archived: archived ?? this.archived,
    hasPlayed: hasPlayed ?? this.hasPlayed,
    uid: uid.present ? uid.value : this.uid,
    dirty: dirty ?? this.dirty,
    avatarIcon: avatarIcon.present ? avatarIcon.value : this.avatarIcon,
    avatarColor: avatarColor.present ? avatarColor.value : this.avatarColor,
    friendAccount: friendAccount.present
        ? friendAccount.value
        : this.friendAccount,
    linkedTo: linkedTo.present ? linkedTo.value : this.linkedTo,
  );
  StoredPlayer copyWithCompanion(PlayersCompanion data) {
    return StoredPlayer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      archived: data.archived.present ? data.archived.value : this.archived,
      hasPlayed: data.hasPlayed.present ? data.hasPlayed.value : this.hasPlayed,
      uid: data.uid.present ? data.uid.value : this.uid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      avatarIcon: data.avatarIcon.present
          ? data.avatarIcon.value
          : this.avatarIcon,
      avatarColor: data.avatarColor.present
          ? data.avatarColor.value
          : this.avatarColor,
      friendAccount: data.friendAccount.present
          ? data.friendAccount.value
          : this.friendAccount,
      linkedTo: data.linkedTo.present ? data.linkedTo.value : this.linkedTo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredPlayer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archived: $archived, ')
          ..write('hasPlayed: $hasPlayed, ')
          ..write('uid: $uid, ')
          ..write('dirty: $dirty, ')
          ..write('avatarIcon: $avatarIcon, ')
          ..write('avatarColor: $avatarColor, ')
          ..write('friendAccount: $friendAccount, ')
          ..write('linkedTo: $linkedTo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    archived,
    hasPlayed,
    uid,
    dirty,
    avatarIcon,
    avatarColor,
    friendAccount,
    linkedTo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredPlayer &&
          other.id == this.id &&
          other.name == this.name &&
          other.archived == this.archived &&
          other.hasPlayed == this.hasPlayed &&
          other.uid == this.uid &&
          other.dirty == this.dirty &&
          other.avatarIcon == this.avatarIcon &&
          other.avatarColor == this.avatarColor &&
          other.friendAccount == this.friendAccount &&
          other.linkedTo == this.linkedTo);
}

class PlayersCompanion extends UpdateCompanion<StoredPlayer> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> archived;
  final Value<bool> hasPlayed;
  final Value<String?> uid;
  final Value<bool> dirty;
  final Value<String?> avatarIcon;
  final Value<String?> avatarColor;
  final Value<String?> friendAccount;
  final Value<String?> linkedTo;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.archived = const Value.absent(),
    this.hasPlayed = const Value.absent(),
    this.uid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.avatarIcon = const Value.absent(),
    this.avatarColor = const Value.absent(),
    this.friendAccount = const Value.absent(),
    this.linkedTo = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.archived = const Value.absent(),
    this.hasPlayed = const Value.absent(),
    this.uid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.avatarIcon = const Value.absent(),
    this.avatarColor = const Value.absent(),
    this.friendAccount = const Value.absent(),
    this.linkedTo = const Value.absent(),
  }) : name = Value(name);
  static Insertable<StoredPlayer> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? archived,
    Expression<bool>? hasPlayed,
    Expression<String>? uid,
    Expression<bool>? dirty,
    Expression<String>? avatarIcon,
    Expression<String>? avatarColor,
    Expression<String>? friendAccount,
    Expression<String>? linkedTo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (archived != null) 'archived': archived,
      if (hasPlayed != null) 'has_played': hasPlayed,
      if (uid != null) 'uid': uid,
      if (dirty != null) 'dirty': dirty,
      if (avatarIcon != null) 'avatar_icon': avatarIcon,
      if (avatarColor != null) 'avatar_color': avatarColor,
      if (friendAccount != null) 'friend_account': friendAccount,
      if (linkedTo != null) 'linked_to': linkedTo,
    });
  }

  PlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? archived,
    Value<bool>? hasPlayed,
    Value<String?>? uid,
    Value<bool>? dirty,
    Value<String?>? avatarIcon,
    Value<String?>? avatarColor,
    Value<String?>? friendAccount,
    Value<String?>? linkedTo,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      archived: archived ?? this.archived,
      hasPlayed: hasPlayed ?? this.hasPlayed,
      uid: uid ?? this.uid,
      dirty: dirty ?? this.dirty,
      avatarIcon: avatarIcon ?? this.avatarIcon,
      avatarColor: avatarColor ?? this.avatarColor,
      friendAccount: friendAccount ?? this.friendAccount,
      linkedTo: linkedTo ?? this.linkedTo,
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
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (hasPlayed.present) {
      map['has_played'] = Variable<bool>(hasPlayed.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (avatarIcon.present) {
      map['avatar_icon'] = Variable<String>(avatarIcon.value);
    }
    if (avatarColor.present) {
      map['avatar_color'] = Variable<String>(avatarColor.value);
    }
    if (friendAccount.present) {
      map['friend_account'] = Variable<String>(friendAccount.value);
    }
    if (linkedTo.present) {
      map['linked_to'] = Variable<String>(linkedTo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archived: $archived, ')
          ..write('hasPlayed: $hasPlayed, ')
          ..write('uid: $uid, ')
          ..write('dirty: $dirty, ')
          ..write('avatarIcon: $avatarIcon, ')
          ..write('avatarColor: $avatarColor, ')
          ..write('friendAccount: $friendAccount, ')
          ..write('linkedTo: $linkedTo')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, StoredSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  StoredSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class StoredSetting extends DataClass implements Insertable<StoredSetting> {
  final String key;
  final String value;
  const StoredSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory StoredSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  StoredSetting copyWith({String? key, String? value}) =>
      StoredSetting(key: key ?? this.key, value: value ?? this.value);
  StoredSetting copyWithCompanion(SettingsCompanion data) {
    return StoredSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<StoredSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<StoredSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncDeletionsTable extends SyncDeletions
    with TableInfo<$SyncDeletionsTable, StoredDeletion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncDeletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uid, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_deletions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredDeletion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  StoredDeletion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredDeletion(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $SyncDeletionsTable createAlias(String alias) {
    return $SyncDeletionsTable(attachedDatabase, alias);
  }
}

class StoredDeletion extends DataClass implements Insertable<StoredDeletion> {
  final String uid;

  /// `session` or `player`.
  final String kind;
  const StoredDeletion({required this.uid, required this.kind});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  SyncDeletionsCompanion toCompanion(bool nullToAbsent) {
    return SyncDeletionsCompanion(uid: Value(uid), kind: Value(kind));
  }

  factory StoredDeletion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredDeletion(
      uid: serializer.fromJson<String>(json['uid']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'kind': serializer.toJson<String>(kind),
    };
  }

  StoredDeletion copyWith({String? uid, String? kind}) =>
      StoredDeletion(uid: uid ?? this.uid, kind: kind ?? this.kind);
  StoredDeletion copyWithCompanion(SyncDeletionsCompanion data) {
    return StoredDeletion(
      uid: data.uid.present ? data.uid.value : this.uid,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredDeletion(')
          ..write('uid: $uid, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uid, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredDeletion &&
          other.uid == this.uid &&
          other.kind == this.kind);
}

class SyncDeletionsCompanion extends UpdateCompanion<StoredDeletion> {
  final Value<String> uid;
  final Value<String> kind;
  final Value<int> rowid;
  const SyncDeletionsCompanion({
    this.uid = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncDeletionsCompanion.insert({
    required String uid,
    required String kind,
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       kind = Value(kind);
  static Insertable<StoredDeletion> custom({
    Expression<String>? uid,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncDeletionsCompanion copyWith({
    Value<String>? uid,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return SyncDeletionsCompanion(
      uid: uid ?? this.uid,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncDeletionsCompanion(')
          ..write('uid: $uid, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SessionEventsTable sessionEvents = $SessionEventsTable(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $SyncDeletionsTable syncDeletions = $SyncDeletionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sessions,
    sessionEvents,
    players,
    settings,
    syncDeletions,
  ];
}

typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<DateTime> createdAt,
  Value<String?> uid,
  Value<bool> dirty,
  Value<bool> inAccount,
  Value<bool> fromFriend,
  Value<String?> ownerAccount,
  Value<bool> hidden,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<DateTime> createdAt,
  Value<String?> uid,
  Value<bool> dirty,
  Value<bool> inAccount,
  Value<bool> fromFriend,
  Value<String?> ownerAccount,
  Value<bool> hidden,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, StoredSession> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionEventsTable, List<StoredEvent>>
  _sessionEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionEvents,
    aliasName: 'sessions__id__session_events__session_id',
  );

  $$SessionEventsTableProcessedTableManager get sessionEventsRefs {
    final manager = $$SessionEventsTableTableManager(
      $_db,
      $_db.sessionEvents,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inAccount => $composableBuilder(
    column: $table.inAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromFriend => $composableBuilder(
    column: $table.fromFriend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerAccount => $composableBuilder(
    column: $table.ownerAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionEventsRefs(
    Expression<bool> Function($$SessionEventsTableFilterComposer f) f,
  ) {
    final $$SessionEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionEventsTableFilterComposer(
            $db: $db,
            $table: $db.sessionEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inAccount => $composableBuilder(
    column: $table.inAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromFriend => $composableBuilder(
    column: $table.fromFriend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerAccount => $composableBuilder(
    column: $table.ownerAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<bool> get inAccount =>
      $composableBuilder(column: $table.inAccount, builder: (column) => column);

  GeneratedColumn<bool> get fromFriend => $composableBuilder(
    column: $table.fromFriend,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerAccount => $composableBuilder(
    column: $table.ownerAccount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  Expression<T> sessionEventsRefs<T extends Object>(
    Expression<T> Function($$SessionEventsTableAnnotationComposer a) f,
  ) {
    final $$SessionEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          StoredSession,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (StoredSession, $$SessionsTableReferences),
          StoredSession,
          PrefetchHooks Function({bool sessionEventsRefs})
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> uid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> inAccount = const Value.absent(),
                Value<bool> fromFriend = const Value.absent(),
                Value<String?> ownerAccount = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                createdAt: createdAt,
                uid: uid,
                dirty: dirty,
                inAccount: inAccount,
                fromFriend: fromFriend,
                ownerAccount: ownerAccount,
                hidden: hidden,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> uid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<bool> inAccount = const Value.absent(),
                Value<bool> fromFriend = const Value.absent(),
                Value<String?> ownerAccount = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                createdAt: createdAt,
                uid: uid,
                dirty: dirty,
                inAccount: inAccount,
                fromFriend: fromFriend,
                ownerAccount: ownerAccount,
                hidden: hidden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, StoredSession>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionEventsRefs) db.sessionEvents,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionEventsRefs)
                    await $_getPrefetchedData<
                      StoredSession,
                      $SessionsTable,
                      StoredEvent
                    >(
                      currentTable: table,
                      referencedTable: $$SessionsTableReferences
                          ._sessionEventsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SessionsTableReferences(
                        db,
                        table,
                        p0,
                      ).sessionEventsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sessionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      StoredSession,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (StoredSession, $$SessionsTableReferences),
      StoredSession,
      PrefetchHooks Function({bool sessionEventsRefs})
    >;
typedef $$SessionEventsTableCreateCompanionBuilder =
    SessionEventsCompanion Function({
      required int sessionId,
      required int seq,
      required String type,
      required String payload,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });
typedef $$SessionEventsTableUpdateCompanionBuilder =
    SessionEventsCompanion Function({
      Value<int> sessionId,
      Value<int> seq,
      Value<String> type,
      Value<String> payload,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

final class $$SessionEventsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionEventsTable, StoredEvent> {
  $$SessionEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('session_events__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionEventsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionEventsTable> {
  $$SessionEventsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionEventsTable> {
  $$SessionEventsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionEventsTable> {
  $$SessionEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionEventsTable,
          StoredEvent,
          $$SessionEventsTableFilterComposer,
          $$SessionEventsTableOrderingComposer,
          $$SessionEventsTableAnnotationComposer,
          $$SessionEventsTableCreateCompanionBuilder,
          $$SessionEventsTableUpdateCompanionBuilder,
          (StoredEvent, $$SessionEventsTableReferences),
          StoredEvent,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SessionEventsTableTableManager(_$AppDatabase db, $SessionEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sessionId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionEventsCompanion(
                sessionId: sessionId,
                seq: seq,
                type: type,
                payload: payload,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int sessionId,
                required int seq,
                required String type,
                required String payload,
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionEventsCompanion.insert(
                sessionId: sessionId,
                seq: seq,
                type: type,
                payload: payload,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionEventsTable, StoredEvent>(table),
                  $$SessionEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SessionEventsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SessionEventsTableReferences
                            ._sessionIdTable(db)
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

typedef $$SessionEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionEventsTable,
      StoredEvent,
      $$SessionEventsTableFilterComposer,
      $$SessionEventsTableOrderingComposer,
      $$SessionEventsTableAnnotationComposer,
      $$SessionEventsTableCreateCompanionBuilder,
      $$SessionEventsTableUpdateCompanionBuilder,
      (StoredEvent, $$SessionEventsTableReferences),
      StoredEvent,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  required String name,
  Value<bool> archived,
  Value<bool> hasPlayed,
  Value<String?> uid,
  Value<bool> dirty,
  Value<String?> avatarIcon,
  Value<String?> avatarColor,
  Value<String?> friendAccount,
  Value<String?> linkedTo,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> archived,
  Value<bool> hasPlayed,
  Value<String?> uid,
  Value<bool> dirty,
  Value<String?> avatarIcon,
  Value<String?> avatarColor,
  Value<String?> friendAccount,
  Value<String?> linkedTo,
});

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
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

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPlayed => $composableBuilder(
    column: $table.hasPlayed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarIcon => $composableBuilder(
    column: $table.avatarIcon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarColor => $composableBuilder(
    column: $table.avatarColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get friendAccount => $composableBuilder(
    column: $table.friendAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedTo => $composableBuilder(
    column: $table.linkedTo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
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

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPlayed => $composableBuilder(
    column: $table.hasPlayed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarIcon => $composableBuilder(
    column: $table.avatarIcon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarColor => $composableBuilder(
    column: $table.avatarColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get friendAccount => $composableBuilder(
    column: $table.friendAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedTo => $composableBuilder(
    column: $table.linkedTo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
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

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<bool> get hasPlayed =>
      $composableBuilder(column: $table.hasPlayed, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get avatarIcon => $composableBuilder(
    column: $table.avatarIcon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarColor => $composableBuilder(
    column: $table.avatarColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get friendAccount => $composableBuilder(
    column: $table.friendAccount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedTo =>
      $composableBuilder(column: $table.linkedTo, builder: (column) => column);
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          StoredPlayer,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (
            StoredPlayer,
            BaseReferences<_$AppDatabase, $PlayersTable, StoredPlayer>,
          ),
          StoredPlayer,
          PrefetchHooks Function()
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> hasPlayed = const Value.absent(),
                Value<String?> uid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> avatarIcon = const Value.absent(),
                Value<String?> avatarColor = const Value.absent(),
                Value<String?> friendAccount = const Value.absent(),
                Value<String?> linkedTo = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                name: name,
                archived: archived,
                hasPlayed: hasPlayed,
                uid: uid,
                dirty: dirty,
                avatarIcon: avatarIcon,
                avatarColor: avatarColor,
                friendAccount: friendAccount,
                linkedTo: linkedTo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> archived = const Value.absent(),
                Value<bool> hasPlayed = const Value.absent(),
                Value<String?> uid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> avatarIcon = const Value.absent(),
                Value<String?> avatarColor = const Value.absent(),
                Value<String?> friendAccount = const Value.absent(),
                Value<String?> linkedTo = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                name: name,
                archived: archived,
                hasPlayed: hasPlayed,
                uid: uid,
                dirty: dirty,
                avatarIcon: avatarIcon,
                avatarColor: avatarColor,
                friendAccount: friendAccount,
                linkedTo: linkedTo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, StoredPlayer>(table),
                  BaseReferences<_$AppDatabase, $PlayersTable, StoredPlayer>(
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

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      StoredPlayer,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (
        StoredPlayer,
        BaseReferences<_$AppDatabase, $PlayersTable, StoredPlayer>,
      ),
      StoredPlayer,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          StoredSetting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            StoredSetting,
            BaseReferences<_$AppDatabase, $SettingsTable, StoredSetting>,
          ),
          StoredSetting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, StoredSetting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, StoredSetting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      StoredSetting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (
        StoredSetting,
        BaseReferences<_$AppDatabase, $SettingsTable, StoredSetting>,
      ),
      StoredSetting,
      PrefetchHooks Function()
    >;
typedef $$SyncDeletionsTableCreateCompanionBuilder =
    SyncDeletionsCompanion Function({
      required String uid,
      required String kind,
      Value<int> rowid,
    });
typedef $$SyncDeletionsTableUpdateCompanionBuilder =
    SyncDeletionsCompanion Function({
      Value<String> uid,
      Value<String> kind,
      Value<int> rowid,
    });

class $$SyncDeletionsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncDeletionsTable> {
  $$SyncDeletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncDeletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncDeletionsTable> {
  $$SyncDeletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncDeletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncDeletionsTable> {
  $$SyncDeletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$SyncDeletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncDeletionsTable,
          StoredDeletion,
          $$SyncDeletionsTableFilterComposer,
          $$SyncDeletionsTableOrderingComposer,
          $$SyncDeletionsTableAnnotationComposer,
          $$SyncDeletionsTableCreateCompanionBuilder,
          $$SyncDeletionsTableUpdateCompanionBuilder,
          (
            StoredDeletion,
            BaseReferences<_$AppDatabase, $SyncDeletionsTable, StoredDeletion>,
          ),
          StoredDeletion,
          PrefetchHooks Function()
        > {
  $$SyncDeletionsTableTableManager(_$AppDatabase db, $SyncDeletionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncDeletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncDeletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncDeletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> uid = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncDeletionsCompanion(uid: uid, kind: kind, rowid: rowid),
          createCompanionCallback:
              ({
                required String uid,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => SyncDeletionsCompanion.insert(
                uid: uid,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncDeletionsTable, StoredDeletion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncDeletionsTable,
                    StoredDeletion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncDeletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncDeletionsTable,
      StoredDeletion,
      $$SyncDeletionsTableFilterComposer,
      $$SyncDeletionsTableOrderingComposer,
      $$SyncDeletionsTableAnnotationComposer,
      $$SyncDeletionsTableCreateCompanionBuilder,
      $$SyncDeletionsTableUpdateCompanionBuilder,
      (
        StoredDeletion,
        BaseReferences<_$AppDatabase, $SyncDeletionsTable, StoredDeletion>,
      ),
      StoredDeletion,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SessionEventsTableTableManager get sessionEvents =>
      $$SessionEventsTableTableManager(_db, _db.sessionEvents);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$SyncDeletionsTableTableManager get syncDeletions =>
      $$SyncDeletionsTableTableManager(_db, _db.syncDeletions);
}
