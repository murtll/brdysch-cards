// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalDecksTable extends LocalDecks
    with TableInfo<$LocalDecksTable, LocalDeck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('en-US'));
  static const VerificationMeta _srsSettingsJsonMeta =
      const VerificationMeta('srsSettingsJson');
  @override
  late final GeneratedColumn<String> srsSettingsJson = GeneratedColumn<String>(
      'srs_settings_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _sourceDeckIdMeta =
      const VerificationMeta('sourceDeckId');
  @override
  late final GeneratedColumn<String> sourceDeckId = GeneratedColumn<String>(
      'source_deck_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _boardIdMeta =
      const VerificationMeta('boardId');
  @override
  late final GeneratedColumn<String> boardId = GeneratedColumn<String>(
      'board_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _boardTitleMeta =
      const VerificationMeta('boardTitle');
  @override
  late final GeneratedColumn<String> boardTitle = GeneratedColumn<String>(
      'board_title', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recipientModeMeta =
      const VerificationMeta('recipientMode');
  @override
  late final GeneratedColumn<String> recipientMode = GeneratedColumn<String>(
      'recipient_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('custom'));
  static const VerificationMeta _canEditMeta =
      const VerificationMeta('canEdit');
  @override
  late final GeneratedColumn<bool> canEdit = GeneratedColumn<bool>(
      'can_edit', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("can_edit" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isOwnerMeta =
      const VerificationMeta('isOwner');
  @override
  late final GeneratedColumn<bool> isOwner = GeneratedColumn<bool>(
      'is_owner', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_owner" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _accessRoleMeta =
      const VerificationMeta('accessRole');
  @override
  late final GeneratedColumn<String> accessRole = GeneratedColumn<String>(
      'access_role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('owner'));
  static const VerificationMeta _memberCountMeta =
      const VerificationMeta('memberCount');
  @override
  late final GeneratedColumn<int> memberCount = GeneratedColumn<int>(
      'member_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _membersPreviewJsonMeta =
      const VerificationMeta('membersPreviewJson');
  @override
  late final GeneratedColumn<String> membersPreviewJson =
      GeneratedColumn<String>('members_preview_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _syncPendingMeta =
      const VerificationMeta('syncPending');
  @override
  late final GeneratedColumn<bool> syncPending = GeneratedColumn<bool>(
      'sync_pending', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sync_pending" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        kind,
        ownerId,
        title,
        description,
        language,
        srsSettingsJson,
        sourceDeckId,
        boardId,
        boardTitle,
        recipientMode,
        canEdit,
        isOwner,
        accessRole,
        memberCount,
        membersPreviewJson,
        syncPending,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_decks';
  @override
  VerificationContext validateIntegrity(Insertable<LocalDeck> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('srs_settings_json')) {
      context.handle(
          _srsSettingsJsonMeta,
          srsSettingsJson.isAcceptableOrUnknown(
              data['srs_settings_json']!, _srsSettingsJsonMeta));
    }
    if (data.containsKey('source_deck_id')) {
      context.handle(
          _sourceDeckIdMeta,
          sourceDeckId.isAcceptableOrUnknown(
              data['source_deck_id']!, _sourceDeckIdMeta));
    }
    if (data.containsKey('board_id')) {
      context.handle(_boardIdMeta,
          boardId.isAcceptableOrUnknown(data['board_id']!, _boardIdMeta));
    }
    if (data.containsKey('board_title')) {
      context.handle(
          _boardTitleMeta,
          boardTitle.isAcceptableOrUnknown(
              data['board_title']!, _boardTitleMeta));
    }
    if (data.containsKey('recipient_mode')) {
      context.handle(
          _recipientModeMeta,
          recipientMode.isAcceptableOrUnknown(
              data['recipient_mode']!, _recipientModeMeta));
    }
    if (data.containsKey('can_edit')) {
      context.handle(_canEditMeta,
          canEdit.isAcceptableOrUnknown(data['can_edit']!, _canEditMeta));
    }
    if (data.containsKey('is_owner')) {
      context.handle(_isOwnerMeta,
          isOwner.isAcceptableOrUnknown(data['is_owner']!, _isOwnerMeta));
    }
    if (data.containsKey('access_role')) {
      context.handle(
          _accessRoleMeta,
          accessRole.isAcceptableOrUnknown(
              data['access_role']!, _accessRoleMeta));
    }
    if (data.containsKey('member_count')) {
      context.handle(
          _memberCountMeta,
          memberCount.isAcceptableOrUnknown(
              data['member_count']!, _memberCountMeta));
    }
    if (data.containsKey('members_preview_json')) {
      context.handle(
          _membersPreviewJsonMeta,
          membersPreviewJson.isAcceptableOrUnknown(
              data['members_preview_json']!, _membersPreviewJsonMeta));
    }
    if (data.containsKey('sync_pending')) {
      context.handle(
          _syncPendingMeta,
          syncPending.isAcceptableOrUnknown(
              data['sync_pending']!, _syncPendingMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDeck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDeck(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      srsSettingsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}srs_settings_json'])!,
      sourceDeckId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_deck_id']),
      boardId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}board_id']),
      boardTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}board_title']),
      recipientMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recipient_mode'])!,
      canEdit: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}can_edit'])!,
      isOwner: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_owner'])!,
      accessRole: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}access_role'])!,
      memberCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_count'])!,
      membersPreviewJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}members_preview_json'])!,
      syncPending: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sync_pending'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalDecksTable createAlias(String alias) {
    return $LocalDecksTable(attachedDatabase, alias);
  }
}

class LocalDeck extends DataClass implements Insertable<LocalDeck> {
  final String id;
  final String kind;
  final String ownerId;
  final String title;
  final String description;
  final String language;
  final String srsSettingsJson;
  final String? sourceDeckId;
  final String? boardId;
  final String? boardTitle;
  final String recipientMode;
  final bool canEdit;
  final bool isOwner;
  final String accessRole;
  final int memberCount;
  final String membersPreviewJson;
  final bool syncPending;
  final int updatedAt;
  final int? deletedAt;
  const LocalDeck(
      {required this.id,
      required this.kind,
      required this.ownerId,
      required this.title,
      required this.description,
      required this.language,
      required this.srsSettingsJson,
      this.sourceDeckId,
      this.boardId,
      this.boardTitle,
      required this.recipientMode,
      required this.canEdit,
      required this.isOwner,
      required this.accessRole,
      required this.memberCount,
      required this.membersPreviewJson,
      required this.syncPending,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['owner_id'] = Variable<String>(ownerId);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['language'] = Variable<String>(language);
    map['srs_settings_json'] = Variable<String>(srsSettingsJson);
    if (!nullToAbsent || sourceDeckId != null) {
      map['source_deck_id'] = Variable<String>(sourceDeckId);
    }
    if (!nullToAbsent || boardId != null) {
      map['board_id'] = Variable<String>(boardId);
    }
    if (!nullToAbsent || boardTitle != null) {
      map['board_title'] = Variable<String>(boardTitle);
    }
    map['recipient_mode'] = Variable<String>(recipientMode);
    map['can_edit'] = Variable<bool>(canEdit);
    map['is_owner'] = Variable<bool>(isOwner);
    map['access_role'] = Variable<String>(accessRole);
    map['member_count'] = Variable<int>(memberCount);
    map['members_preview_json'] = Variable<String>(membersPreviewJson);
    map['sync_pending'] = Variable<bool>(syncPending);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  LocalDecksCompanion toCompanion(bool nullToAbsent) {
    return LocalDecksCompanion(
      id: Value(id),
      kind: Value(kind),
      ownerId: Value(ownerId),
      title: Value(title),
      description: Value(description),
      language: Value(language),
      srsSettingsJson: Value(srsSettingsJson),
      sourceDeckId: sourceDeckId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDeckId),
      boardId: boardId == null && nullToAbsent
          ? const Value.absent()
          : Value(boardId),
      boardTitle: boardTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(boardTitle),
      recipientMode: Value(recipientMode),
      canEdit: Value(canEdit),
      isOwner: Value(isOwner),
      accessRole: Value(accessRole),
      memberCount: Value(memberCount),
      membersPreviewJson: Value(membersPreviewJson),
      syncPending: Value(syncPending),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalDeck.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDeck(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      language: serializer.fromJson<String>(json['language']),
      srsSettingsJson: serializer.fromJson<String>(json['srsSettingsJson']),
      sourceDeckId: serializer.fromJson<String?>(json['sourceDeckId']),
      boardId: serializer.fromJson<String?>(json['boardId']),
      boardTitle: serializer.fromJson<String?>(json['boardTitle']),
      recipientMode: serializer.fromJson<String>(json['recipientMode']),
      canEdit: serializer.fromJson<bool>(json['canEdit']),
      isOwner: serializer.fromJson<bool>(json['isOwner']),
      accessRole: serializer.fromJson<String>(json['accessRole']),
      memberCount: serializer.fromJson<int>(json['memberCount']),
      membersPreviewJson:
          serializer.fromJson<String>(json['membersPreviewJson']),
      syncPending: serializer.fromJson<bool>(json['syncPending']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'ownerId': serializer.toJson<String>(ownerId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'language': serializer.toJson<String>(language),
      'srsSettingsJson': serializer.toJson<String>(srsSettingsJson),
      'sourceDeckId': serializer.toJson<String?>(sourceDeckId),
      'boardId': serializer.toJson<String?>(boardId),
      'boardTitle': serializer.toJson<String?>(boardTitle),
      'recipientMode': serializer.toJson<String>(recipientMode),
      'canEdit': serializer.toJson<bool>(canEdit),
      'isOwner': serializer.toJson<bool>(isOwner),
      'accessRole': serializer.toJson<String>(accessRole),
      'memberCount': serializer.toJson<int>(memberCount),
      'membersPreviewJson': serializer.toJson<String>(membersPreviewJson),
      'syncPending': serializer.toJson<bool>(syncPending),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  LocalDeck copyWith(
          {String? id,
          String? kind,
          String? ownerId,
          String? title,
          String? description,
          String? language,
          String? srsSettingsJson,
          Value<String?> sourceDeckId = const Value.absent(),
          Value<String?> boardId = const Value.absent(),
          Value<String?> boardTitle = const Value.absent(),
          String? recipientMode,
          bool? canEdit,
          bool? isOwner,
          String? accessRole,
          int? memberCount,
          String? membersPreviewJson,
          bool? syncPending,
          int? updatedAt,
          Value<int?> deletedAt = const Value.absent()}) =>
      LocalDeck(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        ownerId: ownerId ?? this.ownerId,
        title: title ?? this.title,
        description: description ?? this.description,
        language: language ?? this.language,
        srsSettingsJson: srsSettingsJson ?? this.srsSettingsJson,
        sourceDeckId:
            sourceDeckId.present ? sourceDeckId.value : this.sourceDeckId,
        boardId: boardId.present ? boardId.value : this.boardId,
        boardTitle: boardTitle.present ? boardTitle.value : this.boardTitle,
        recipientMode: recipientMode ?? this.recipientMode,
        canEdit: canEdit ?? this.canEdit,
        isOwner: isOwner ?? this.isOwner,
        accessRole: accessRole ?? this.accessRole,
        memberCount: memberCount ?? this.memberCount,
        membersPreviewJson: membersPreviewJson ?? this.membersPreviewJson,
        syncPending: syncPending ?? this.syncPending,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalDeck copyWithCompanion(LocalDecksCompanion data) {
    return LocalDeck(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      language: data.language.present ? data.language.value : this.language,
      srsSettingsJson: data.srsSettingsJson.present
          ? data.srsSettingsJson.value
          : this.srsSettingsJson,
      sourceDeckId: data.sourceDeckId.present
          ? data.sourceDeckId.value
          : this.sourceDeckId,
      boardId: data.boardId.present ? data.boardId.value : this.boardId,
      boardTitle:
          data.boardTitle.present ? data.boardTitle.value : this.boardTitle,
      recipientMode: data.recipientMode.present
          ? data.recipientMode.value
          : this.recipientMode,
      canEdit: data.canEdit.present ? data.canEdit.value : this.canEdit,
      isOwner: data.isOwner.present ? data.isOwner.value : this.isOwner,
      accessRole:
          data.accessRole.present ? data.accessRole.value : this.accessRole,
      memberCount:
          data.memberCount.present ? data.memberCount.value : this.memberCount,
      membersPreviewJson: data.membersPreviewJson.present
          ? data.membersPreviewJson.value
          : this.membersPreviewJson,
      syncPending:
          data.syncPending.present ? data.syncPending.value : this.syncPending,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDeck(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('language: $language, ')
          ..write('srsSettingsJson: $srsSettingsJson, ')
          ..write('sourceDeckId: $sourceDeckId, ')
          ..write('boardId: $boardId, ')
          ..write('boardTitle: $boardTitle, ')
          ..write('recipientMode: $recipientMode, ')
          ..write('canEdit: $canEdit, ')
          ..write('isOwner: $isOwner, ')
          ..write('accessRole: $accessRole, ')
          ..write('memberCount: $memberCount, ')
          ..write('membersPreviewJson: $membersPreviewJson, ')
          ..write('syncPending: $syncPending, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      kind,
      ownerId,
      title,
      description,
      language,
      srsSettingsJson,
      sourceDeckId,
      boardId,
      boardTitle,
      recipientMode,
      canEdit,
      isOwner,
      accessRole,
      memberCount,
      membersPreviewJson,
      syncPending,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDeck &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.ownerId == this.ownerId &&
          other.title == this.title &&
          other.description == this.description &&
          other.language == this.language &&
          other.srsSettingsJson == this.srsSettingsJson &&
          other.sourceDeckId == this.sourceDeckId &&
          other.boardId == this.boardId &&
          other.boardTitle == this.boardTitle &&
          other.recipientMode == this.recipientMode &&
          other.canEdit == this.canEdit &&
          other.isOwner == this.isOwner &&
          other.accessRole == this.accessRole &&
          other.memberCount == this.memberCount &&
          other.membersPreviewJson == this.membersPreviewJson &&
          other.syncPending == this.syncPending &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalDecksCompanion extends UpdateCompanion<LocalDeck> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> ownerId;
  final Value<String> title;
  final Value<String> description;
  final Value<String> language;
  final Value<String> srsSettingsJson;
  final Value<String?> sourceDeckId;
  final Value<String?> boardId;
  final Value<String?> boardTitle;
  final Value<String> recipientMode;
  final Value<bool> canEdit;
  final Value<bool> isOwner;
  final Value<String> accessRole;
  final Value<int> memberCount;
  final Value<String> membersPreviewJson;
  final Value<bool> syncPending;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const LocalDecksCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.language = const Value.absent(),
    this.srsSettingsJson = const Value.absent(),
    this.sourceDeckId = const Value.absent(),
    this.boardId = const Value.absent(),
    this.boardTitle = const Value.absent(),
    this.recipientMode = const Value.absent(),
    this.canEdit = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.accessRole = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.membersPreviewJson = const Value.absent(),
    this.syncPending = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDecksCompanion.insert({
    required String id,
    required String kind,
    required String ownerId,
    required String title,
    this.description = const Value.absent(),
    this.language = const Value.absent(),
    this.srsSettingsJson = const Value.absent(),
    this.sourceDeckId = const Value.absent(),
    this.boardId = const Value.absent(),
    this.boardTitle = const Value.absent(),
    this.recipientMode = const Value.absent(),
    this.canEdit = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.accessRole = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.membersPreviewJson = const Value.absent(),
    this.syncPending = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        kind = Value(kind),
        ownerId = Value(ownerId),
        title = Value(title),
        updatedAt = Value(updatedAt);
  static Insertable<LocalDeck> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? ownerId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? language,
    Expression<String>? srsSettingsJson,
    Expression<String>? sourceDeckId,
    Expression<String>? boardId,
    Expression<String>? boardTitle,
    Expression<String>? recipientMode,
    Expression<bool>? canEdit,
    Expression<bool>? isOwner,
    Expression<String>? accessRole,
    Expression<int>? memberCount,
    Expression<String>? membersPreviewJson,
    Expression<bool>? syncPending,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (ownerId != null) 'owner_id': ownerId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (language != null) 'language': language,
      if (srsSettingsJson != null) 'srs_settings_json': srsSettingsJson,
      if (sourceDeckId != null) 'source_deck_id': sourceDeckId,
      if (boardId != null) 'board_id': boardId,
      if (boardTitle != null) 'board_title': boardTitle,
      if (recipientMode != null) 'recipient_mode': recipientMode,
      if (canEdit != null) 'can_edit': canEdit,
      if (isOwner != null) 'is_owner': isOwner,
      if (accessRole != null) 'access_role': accessRole,
      if (memberCount != null) 'member_count': memberCount,
      if (membersPreviewJson != null)
        'members_preview_json': membersPreviewJson,
      if (syncPending != null) 'sync_pending': syncPending,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDecksCompanion copyWith(
      {Value<String>? id,
      Value<String>? kind,
      Value<String>? ownerId,
      Value<String>? title,
      Value<String>? description,
      Value<String>? language,
      Value<String>? srsSettingsJson,
      Value<String?>? sourceDeckId,
      Value<String?>? boardId,
      Value<String?>? boardTitle,
      Value<String>? recipientMode,
      Value<bool>? canEdit,
      Value<bool>? isOwner,
      Value<String>? accessRole,
      Value<int>? memberCount,
      Value<String>? membersPreviewJson,
      Value<bool>? syncPending,
      Value<int>? updatedAt,
      Value<int?>? deletedAt,
      Value<int>? rowid}) {
    return LocalDecksCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      language: language ?? this.language,
      srsSettingsJson: srsSettingsJson ?? this.srsSettingsJson,
      sourceDeckId: sourceDeckId ?? this.sourceDeckId,
      boardId: boardId ?? this.boardId,
      boardTitle: boardTitle ?? this.boardTitle,
      recipientMode: recipientMode ?? this.recipientMode,
      canEdit: canEdit ?? this.canEdit,
      isOwner: isOwner ?? this.isOwner,
      accessRole: accessRole ?? this.accessRole,
      memberCount: memberCount ?? this.memberCount,
      membersPreviewJson: membersPreviewJson ?? this.membersPreviewJson,
      syncPending: syncPending ?? this.syncPending,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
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
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (srsSettingsJson.present) {
      map['srs_settings_json'] = Variable<String>(srsSettingsJson.value);
    }
    if (sourceDeckId.present) {
      map['source_deck_id'] = Variable<String>(sourceDeckId.value);
    }
    if (boardId.present) {
      map['board_id'] = Variable<String>(boardId.value);
    }
    if (boardTitle.present) {
      map['board_title'] = Variable<String>(boardTitle.value);
    }
    if (recipientMode.present) {
      map['recipient_mode'] = Variable<String>(recipientMode.value);
    }
    if (canEdit.present) {
      map['can_edit'] = Variable<bool>(canEdit.value);
    }
    if (isOwner.present) {
      map['is_owner'] = Variable<bool>(isOwner.value);
    }
    if (accessRole.present) {
      map['access_role'] = Variable<String>(accessRole.value);
    }
    if (memberCount.present) {
      map['member_count'] = Variable<int>(memberCount.value);
    }
    if (membersPreviewJson.present) {
      map['members_preview_json'] = Variable<String>(membersPreviewJson.value);
    }
    if (syncPending.present) {
      map['sync_pending'] = Variable<bool>(syncPending.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDecksCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('language: $language, ')
          ..write('srsSettingsJson: $srsSettingsJson, ')
          ..write('sourceDeckId: $sourceDeckId, ')
          ..write('boardId: $boardId, ')
          ..write('boardTitle: $boardTitle, ')
          ..write('recipientMode: $recipientMode, ')
          ..write('canEdit: $canEdit, ')
          ..write('isOwner: $isOwner, ')
          ..write('accessRole: $accessRole, ')
          ..write('memberCount: $memberCount, ')
          ..write('membersPreviewJson: $membersPreviewJson, ')
          ..write('syncPending: $syncPending, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCardsTable extends LocalCards
    with TableInfo<$LocalCardsTable, LocalCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
      'deck_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _frontMeta = const VerificationMeta('front');
  @override
  late final GeneratedColumn<String> front = GeneratedColumn<String>(
      'front', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _backMeta = const VerificationMeta('back');
  @override
  late final GeneratedColumn<String> back = GeneratedColumn<String>(
      'back', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exampleMeta =
      const VerificationMeta('example');
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
      'example', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _syncPendingMeta =
      const VerificationMeta('syncPending');
  @override
  late final GeneratedColumn<bool> syncPending = GeneratedColumn<bool>(
      'sync_pending', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sync_pending" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        deckId,
        front,
        back,
        example,
        position,
        syncPending,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_cards';
  @override
  VerificationContext validateIntegrity(Insertable<LocalCard> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(_deckIdMeta,
          deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta));
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('front')) {
      context.handle(
          _frontMeta, front.isAcceptableOrUnknown(data['front']!, _frontMeta));
    } else if (isInserting) {
      context.missing(_frontMeta);
    }
    if (data.containsKey('back')) {
      context.handle(
          _backMeta, back.isAcceptableOrUnknown(data['back']!, _backMeta));
    } else if (isInserting) {
      context.missing(_backMeta);
    }
    if (data.containsKey('example')) {
      context.handle(_exampleMeta,
          example.isAcceptableOrUnknown(data['example']!, _exampleMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    if (data.containsKey('sync_pending')) {
      context.handle(
          _syncPendingMeta,
          syncPending.isAcceptableOrUnknown(
              data['sync_pending']!, _syncPendingMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCard(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      deckId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deck_id'])!,
      front: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}front'])!,
      back: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}back'])!,
      example: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}example'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      syncPending: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sync_pending'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalCardsTable createAlias(String alias) {
    return $LocalCardsTable(attachedDatabase, alias);
  }
}

class LocalCard extends DataClass implements Insertable<LocalCard> {
  final String id;
  final String deckId;
  final String front;
  final String back;
  final String example;
  final int position;
  final bool syncPending;
  final int updatedAt;
  final int? deletedAt;
  const LocalCard(
      {required this.id,
      required this.deckId,
      required this.front,
      required this.back,
      required this.example,
      required this.position,
      required this.syncPending,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck_id'] = Variable<String>(deckId);
    map['front'] = Variable<String>(front);
    map['back'] = Variable<String>(back);
    map['example'] = Variable<String>(example);
    map['position'] = Variable<int>(position);
    map['sync_pending'] = Variable<bool>(syncPending);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  LocalCardsCompanion toCompanion(bool nullToAbsent) {
    return LocalCardsCompanion(
      id: Value(id),
      deckId: Value(deckId),
      front: Value(front),
      back: Value(back),
      example: Value(example),
      position: Value(position),
      syncPending: Value(syncPending),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalCard.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCard(
      id: serializer.fromJson<String>(json['id']),
      deckId: serializer.fromJson<String>(json['deckId']),
      front: serializer.fromJson<String>(json['front']),
      back: serializer.fromJson<String>(json['back']),
      example: serializer.fromJson<String>(json['example']),
      position: serializer.fromJson<int>(json['position']),
      syncPending: serializer.fromJson<bool>(json['syncPending']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckId': serializer.toJson<String>(deckId),
      'front': serializer.toJson<String>(front),
      'back': serializer.toJson<String>(back),
      'example': serializer.toJson<String>(example),
      'position': serializer.toJson<int>(position),
      'syncPending': serializer.toJson<bool>(syncPending),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  LocalCard copyWith(
          {String? id,
          String? deckId,
          String? front,
          String? back,
          String? example,
          int? position,
          bool? syncPending,
          int? updatedAt,
          Value<int?> deletedAt = const Value.absent()}) =>
      LocalCard(
        id: id ?? this.id,
        deckId: deckId ?? this.deckId,
        front: front ?? this.front,
        back: back ?? this.back,
        example: example ?? this.example,
        position: position ?? this.position,
        syncPending: syncPending ?? this.syncPending,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalCard copyWithCompanion(LocalCardsCompanion data) {
    return LocalCard(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      front: data.front.present ? data.front.value : this.front,
      back: data.back.present ? data.back.value : this.back,
      example: data.example.present ? data.example.value : this.example,
      position: data.position.present ? data.position.value : this.position,
      syncPending:
          data.syncPending.present ? data.syncPending.value : this.syncPending,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCard(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('example: $example, ')
          ..write('position: $position, ')
          ..write('syncPending: $syncPending, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deckId, front, back, example, position,
      syncPending, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCard &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.front == this.front &&
          other.back == this.back &&
          other.example == this.example &&
          other.position == this.position &&
          other.syncPending == this.syncPending &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalCardsCompanion extends UpdateCompanion<LocalCard> {
  final Value<String> id;
  final Value<String> deckId;
  final Value<String> front;
  final Value<String> back;
  final Value<String> example;
  final Value<int> position;
  final Value<bool> syncPending;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const LocalCardsCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.front = const Value.absent(),
    this.back = const Value.absent(),
    this.example = const Value.absent(),
    this.position = const Value.absent(),
    this.syncPending = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCardsCompanion.insert({
    required String id,
    required String deckId,
    required String front,
    required String back,
    this.example = const Value.absent(),
    this.position = const Value.absent(),
    this.syncPending = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        deckId = Value(deckId),
        front = Value(front),
        back = Value(back),
        updatedAt = Value(updatedAt);
  static Insertable<LocalCard> custom({
    Expression<String>? id,
    Expression<String>? deckId,
    Expression<String>? front,
    Expression<String>? back,
    Expression<String>? example,
    Expression<int>? position,
    Expression<bool>? syncPending,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (front != null) 'front': front,
      if (back != null) 'back': back,
      if (example != null) 'example': example,
      if (position != null) 'position': position,
      if (syncPending != null) 'sync_pending': syncPending,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCardsCompanion copyWith(
      {Value<String>? id,
      Value<String>? deckId,
      Value<String>? front,
      Value<String>? back,
      Value<String>? example,
      Value<int>? position,
      Value<bool>? syncPending,
      Value<int>? updatedAt,
      Value<int?>? deletedAt,
      Value<int>? rowid}) {
    return LocalCardsCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      front: front ?? this.front,
      back: back ?? this.back,
      example: example ?? this.example,
      position: position ?? this.position,
      syncPending: syncPending ?? this.syncPending,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (front.present) {
      map['front'] = Variable<String>(front.value);
    }
    if (back.present) {
      map['back'] = Variable<String>(back.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (syncPending.present) {
      map['sync_pending'] = Variable<bool>(syncPending.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCardsCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('example: $example, ')
          ..write('position: $position, ')
          ..write('syncPending: $syncPending, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalProgressTable extends LocalProgress
    with TableInfo<$LocalProgressTable, LocalProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
      'card_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('new'));
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
      'due_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _intervalDaysMeta =
      const VerificationMeta('intervalDays');
  @override
  late final GeneratedColumn<double> intervalDays = GeneratedColumn<double>(
      'interval_days', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.5));
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
      'reps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
      'lapses', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _easyStreakMeta =
      const VerificationMeta('easyStreak');
  @override
  late final GeneratedColumn<int> easyStreak = GeneratedColumn<int>(
      'easy_streak', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _learnedMeta =
      const VerificationMeta('learned');
  @override
  late final GeneratedColumn<bool> learned = GeneratedColumn<bool>(
      'learned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("learned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _learnedSyncPendingMeta =
      const VerificationMeta('learnedSyncPending');
  @override
  late final GeneratedColumn<bool> learnedSyncPending = GeneratedColumn<bool>(
      'learned_sync_pending', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("learned_sync_pending" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _lastReviewedAtMeta =
      const VerificationMeta('lastReviewedAt');
  @override
  late final GeneratedColumn<int> lastReviewedAt = GeneratedColumn<int>(
      'last_reviewed_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        cardId,
        ownerId,
        state,
        dueAt,
        intervalDays,
        easeFactor,
        reps,
        lapses,
        easyStreak,
        learned,
        learnedSyncPending,
        lastReviewedAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_progress';
  @override
  VerificationContext validateIntegrity(Insertable<LocalProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('due_at')) {
      context.handle(
          _dueAtMeta, dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta));
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
          _intervalDaysMeta,
          intervalDays.isAcceptableOrUnknown(
              data['interval_days']!, _intervalDaysMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    }
    if (data.containsKey('reps')) {
      context.handle(
          _repsMeta, reps.isAcceptableOrUnknown(data['reps']!, _repsMeta));
    }
    if (data.containsKey('lapses')) {
      context.handle(_lapsesMeta,
          lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta));
    }
    if (data.containsKey('easy_streak')) {
      context.handle(
          _easyStreakMeta,
          easyStreak.isAcceptableOrUnknown(
              data['easy_streak']!, _easyStreakMeta));
    }
    if (data.containsKey('learned')) {
      context.handle(_learnedMeta,
          learned.isAcceptableOrUnknown(data['learned']!, _learnedMeta));
    }
    if (data.containsKey('learned_sync_pending')) {
      context.handle(
          _learnedSyncPendingMeta,
          learnedSyncPending.isAcceptableOrUnknown(
              data['learned_sync_pending']!, _learnedSyncPendingMeta));
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
          _lastReviewedAtMeta,
          lastReviewedAt.isAcceptableOrUnknown(
              data['last_reviewed_at']!, _lastReviewedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId, ownerId};
  @override
  LocalProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProgressData(
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_id'])!,
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      dueAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}due_at'])!,
      intervalDays: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}interval_days'])!,
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      reps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reps'])!,
      lapses: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}lapses'])!,
      easyStreak: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}easy_streak'])!,
      learned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}learned'])!,
      learnedSyncPending: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}learned_sync_pending'])!,
      lastReviewedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_reviewed_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalProgressTable createAlias(String alias) {
    return $LocalProgressTable(attachedDatabase, alias);
  }
}

class LocalProgressData extends DataClass
    implements Insertable<LocalProgressData> {
  final String cardId;
  final String ownerId;
  final String state;
  final int dueAt;
  final double intervalDays;
  final double easeFactor;
  final int reps;
  final int lapses;
  final int easyStreak;
  final bool learned;
  final bool learnedSyncPending;
  final int? lastReviewedAt;
  final int updatedAt;
  const LocalProgressData(
      {required this.cardId,
      required this.ownerId,
      required this.state,
      required this.dueAt,
      required this.intervalDays,
      required this.easeFactor,
      required this.reps,
      required this.lapses,
      required this.easyStreak,
      required this.learned,
      required this.learnedSyncPending,
      this.lastReviewedAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['owner_id'] = Variable<String>(ownerId);
    map['state'] = Variable<String>(state);
    map['due_at'] = Variable<int>(dueAt);
    map['interval_days'] = Variable<double>(intervalDays);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    map['easy_streak'] = Variable<int>(easyStreak);
    map['learned'] = Variable<bool>(learned);
    map['learned_sync_pending'] = Variable<bool>(learnedSyncPending);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalProgressCompanion toCompanion(bool nullToAbsent) {
    return LocalProgressCompanion(
      cardId: Value(cardId),
      ownerId: Value(ownerId),
      state: Value(state),
      dueAt: Value(dueAt),
      intervalDays: Value(intervalDays),
      easeFactor: Value(easeFactor),
      reps: Value(reps),
      lapses: Value(lapses),
      easyStreak: Value(easyStreak),
      learned: Value(learned),
      learnedSyncPending: Value(learnedSyncPending),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProgressData(
      cardId: serializer.fromJson<String>(json['cardId']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      state: serializer.fromJson<String>(json['state']),
      dueAt: serializer.fromJson<int>(json['dueAt']),
      intervalDays: serializer.fromJson<double>(json['intervalDays']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      easyStreak: serializer.fromJson<int>(json['easyStreak']),
      learned: serializer.fromJson<bool>(json['learned']),
      learnedSyncPending: serializer.fromJson<bool>(json['learnedSyncPending']),
      lastReviewedAt: serializer.fromJson<int?>(json['lastReviewedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'ownerId': serializer.toJson<String>(ownerId),
      'state': serializer.toJson<String>(state),
      'dueAt': serializer.toJson<int>(dueAt),
      'intervalDays': serializer.toJson<double>(intervalDays),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'easyStreak': serializer.toJson<int>(easyStreak),
      'learned': serializer.toJson<bool>(learned),
      'learnedSyncPending': serializer.toJson<bool>(learnedSyncPending),
      'lastReviewedAt': serializer.toJson<int?>(lastReviewedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalProgressData copyWith(
          {String? cardId,
          String? ownerId,
          String? state,
          int? dueAt,
          double? intervalDays,
          double? easeFactor,
          int? reps,
          int? lapses,
          int? easyStreak,
          bool? learned,
          bool? learnedSyncPending,
          Value<int?> lastReviewedAt = const Value.absent(),
          int? updatedAt}) =>
      LocalProgressData(
        cardId: cardId ?? this.cardId,
        ownerId: ownerId ?? this.ownerId,
        state: state ?? this.state,
        dueAt: dueAt ?? this.dueAt,
        intervalDays: intervalDays ?? this.intervalDays,
        easeFactor: easeFactor ?? this.easeFactor,
        reps: reps ?? this.reps,
        lapses: lapses ?? this.lapses,
        easyStreak: easyStreak ?? this.easyStreak,
        learned: learned ?? this.learned,
        learnedSyncPending: learnedSyncPending ?? this.learnedSyncPending,
        lastReviewedAt:
            lastReviewedAt.present ? lastReviewedAt.value : this.lastReviewedAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalProgressData copyWithCompanion(LocalProgressCompanion data) {
    return LocalProgressData(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      state: data.state.present ? data.state.value : this.state,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      easyStreak:
          data.easyStreak.present ? data.easyStreak.value : this.easyStreak,
      learned: data.learned.present ? data.learned.value : this.learned,
      learnedSyncPending: data.learnedSyncPending.present
          ? data.learnedSyncPending.value
          : this.learnedSyncPending,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProgressData(')
          ..write('cardId: $cardId, ')
          ..write('ownerId: $ownerId, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('easyStreak: $easyStreak, ')
          ..write('learned: $learned, ')
          ..write('learnedSyncPending: $learnedSyncPending, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      cardId,
      ownerId,
      state,
      dueAt,
      intervalDays,
      easeFactor,
      reps,
      lapses,
      easyStreak,
      learned,
      learnedSyncPending,
      lastReviewedAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProgressData &&
          other.cardId == this.cardId &&
          other.ownerId == this.ownerId &&
          other.state == this.state &&
          other.dueAt == this.dueAt &&
          other.intervalDays == this.intervalDays &&
          other.easeFactor == this.easeFactor &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.easyStreak == this.easyStreak &&
          other.learned == this.learned &&
          other.learnedSyncPending == this.learnedSyncPending &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.updatedAt == this.updatedAt);
}

class LocalProgressCompanion extends UpdateCompanion<LocalProgressData> {
  final Value<String> cardId;
  final Value<String> ownerId;
  final Value<String> state;
  final Value<int> dueAt;
  final Value<double> intervalDays;
  final Value<double> easeFactor;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int> easyStreak;
  final Value<bool> learned;
  final Value<bool> learnedSyncPending;
  final Value<int?> lastReviewedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalProgressCompanion({
    this.cardId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.easyStreak = const Value.absent(),
    this.learned = const Value.absent(),
    this.learnedSyncPending = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalProgressCompanion.insert({
    required String cardId,
    required String ownerId,
    this.state = const Value.absent(),
    required int dueAt,
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.easyStreak = const Value.absent(),
    this.learned = const Value.absent(),
    this.learnedSyncPending = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : cardId = Value(cardId),
        ownerId = Value(ownerId),
        dueAt = Value(dueAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalProgressData> custom({
    Expression<String>? cardId,
    Expression<String>? ownerId,
    Expression<String>? state,
    Expression<int>? dueAt,
    Expression<double>? intervalDays,
    Expression<double>? easeFactor,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? easyStreak,
    Expression<bool>? learned,
    Expression<bool>? learnedSyncPending,
    Expression<int>? lastReviewedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (ownerId != null) 'owner_id': ownerId,
      if (state != null) 'state': state,
      if (dueAt != null) 'due_at': dueAt,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (easyStreak != null) 'easy_streak': easyStreak,
      if (learned != null) 'learned': learned,
      if (learnedSyncPending != null)
        'learned_sync_pending': learnedSyncPending,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalProgressCompanion copyWith(
      {Value<String>? cardId,
      Value<String>? ownerId,
      Value<String>? state,
      Value<int>? dueAt,
      Value<double>? intervalDays,
      Value<double>? easeFactor,
      Value<int>? reps,
      Value<int>? lapses,
      Value<int>? easyStreak,
      Value<bool>? learned,
      Value<bool>? learnedSyncPending,
      Value<int?>? lastReviewedAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return LocalProgressCompanion(
      cardId: cardId ?? this.cardId,
      ownerId: ownerId ?? this.ownerId,
      state: state ?? this.state,
      dueAt: dueAt ?? this.dueAt,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      easyStreak: easyStreak ?? this.easyStreak,
      learned: learned ?? this.learned,
      learnedSyncPending: learnedSyncPending ?? this.learnedSyncPending,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<double>(intervalDays.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (easyStreak.present) {
      map['easy_streak'] = Variable<int>(easyStreak.value);
    }
    if (learned.present) {
      map['learned'] = Variable<bool>(learned.value);
    }
    if (learnedSyncPending.present) {
      map['learned_sync_pending'] = Variable<bool>(learnedSyncPending.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProgressCompanion(')
          ..write('cardId: $cardId, ')
          ..write('ownerId: $ownerId, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('easyStreak: $easyStreak, ')
          ..write('learned: $learned, ')
          ..write('learnedSyncPending: $learnedSyncPending, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalReviewLogsTable extends LocalReviewLogs
    with TableInfo<$LocalReviewLogsTable, LocalReviewLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
      'card_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
      'rating', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _reviewedAtMeta =
      const VerificationMeta('reviewedAt');
  @override
  late final GeneratedColumn<int> reviewedAt = GeneratedColumn<int>(
      'reviewed_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
      'synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, ownerId, cardId, rating, reviewedAt, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_review_logs';
  @override
  VerificationContext validateIntegrity(Insertable<LocalReviewLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(_ratingMeta,
          rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
          _reviewedAtMeta,
          reviewedAt.isAcceptableOrUnknown(
              data['reviewed_at']!, _reviewedAtMeta));
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(_syncedMeta,
          synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReviewLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReviewLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_id'])!,
      rating: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating'])!,
      reviewedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reviewed_at'])!,
      synced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}synced'])!,
    );
  }

  @override
  $LocalReviewLogsTable createAlias(String alias) {
    return $LocalReviewLogsTable(attachedDatabase, alias);
  }
}

class LocalReviewLog extends DataClass implements Insertable<LocalReviewLog> {
  final String id;
  final String ownerId;
  final String cardId;
  final int rating;
  final int reviewedAt;
  final bool synced;
  const LocalReviewLog(
      {required this.id,
      required this.ownerId,
      required this.cardId,
      required this.rating,
      required this.reviewedAt,
      required this.synced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['card_id'] = Variable<String>(cardId);
    map['rating'] = Variable<int>(rating);
    map['reviewed_at'] = Variable<int>(reviewedAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  LocalReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return LocalReviewLogsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      cardId: Value(cardId),
      rating: Value(rating),
      reviewedAt: Value(reviewedAt),
      synced: Value(synced),
    );
  }

  factory LocalReviewLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReviewLog(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      cardId: serializer.fromJson<String>(json['cardId']),
      rating: serializer.fromJson<int>(json['rating']),
      reviewedAt: serializer.fromJson<int>(json['reviewedAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'cardId': serializer.toJson<String>(cardId),
      'rating': serializer.toJson<int>(rating),
      'reviewedAt': serializer.toJson<int>(reviewedAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  LocalReviewLog copyWith(
          {String? id,
          String? ownerId,
          String? cardId,
          int? rating,
          int? reviewedAt,
          bool? synced}) =>
      LocalReviewLog(
        id: id ?? this.id,
        ownerId: ownerId ?? this.ownerId,
        cardId: cardId ?? this.cardId,
        rating: rating ?? this.rating,
        reviewedAt: reviewedAt ?? this.reviewedAt,
        synced: synced ?? this.synced,
      );
  LocalReviewLog copyWithCompanion(LocalReviewLogsCompanion data) {
    return LocalReviewLog(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      rating: data.rating.present ? data.rating.value : this.rating,
      reviewedAt:
          data.reviewedAt.present ? data.reviewedAt.value : this.reviewedAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReviewLog(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, cardId, rating, reviewedAt, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReviewLog &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.cardId == this.cardId &&
          other.rating == this.rating &&
          other.reviewedAt == this.reviewedAt &&
          other.synced == this.synced);
}

class LocalReviewLogsCompanion extends UpdateCompanion<LocalReviewLog> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> cardId;
  final Value<int> rating;
  final Value<int> reviewedAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const LocalReviewLogsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.rating = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalReviewLogsCompanion.insert({
    required String id,
    required String ownerId,
    required String cardId,
    required int rating,
    required int reviewedAt,
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ownerId = Value(ownerId),
        cardId = Value(cardId),
        rating = Value(rating),
        reviewedAt = Value(reviewedAt);
  static Insertable<LocalReviewLog> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? cardId,
    Expression<int>? rating,
    Expression<int>? reviewedAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (cardId != null) 'card_id': cardId,
      if (rating != null) 'rating': rating,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalReviewLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? ownerId,
      Value<String>? cardId,
      Value<int>? rating,
      Value<int>? reviewedAt,
      Value<bool>? synced,
      Value<int>? rowid}) {
    return LocalReviewLogsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      cardId: cardId ?? this.cardId,
      rating: rating ?? this.rating,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      synced: synced ?? this.synced,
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
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(reviewedAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalDecksTable localDecks = $LocalDecksTable(this);
  late final $LocalCardsTable localCards = $LocalCardsTable(this);
  late final $LocalProgressTable localProgress = $LocalProgressTable(this);
  late final $LocalReviewLogsTable localReviewLogs =
      $LocalReviewLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [localDecks, localCards, localProgress, localReviewLogs];
}

typedef $$LocalDecksTableCreateCompanionBuilder = LocalDecksCompanion Function({
  required String id,
  required String kind,
  required String ownerId,
  required String title,
  Value<String> description,
  Value<String> language,
  Value<String> srsSettingsJson,
  Value<String?> sourceDeckId,
  Value<String?> boardId,
  Value<String?> boardTitle,
  Value<String> recipientMode,
  Value<bool> canEdit,
  Value<bool> isOwner,
  Value<String> accessRole,
  Value<int> memberCount,
  Value<String> membersPreviewJson,
  Value<bool> syncPending,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalDecksTableUpdateCompanionBuilder = LocalDecksCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> ownerId,
  Value<String> title,
  Value<String> description,
  Value<String> language,
  Value<String> srsSettingsJson,
  Value<String?> sourceDeckId,
  Value<String?> boardId,
  Value<String?> boardTitle,
  Value<String> recipientMode,
  Value<bool> canEdit,
  Value<bool> isOwner,
  Value<String> accessRole,
  Value<int> memberCount,
  Value<String> membersPreviewJson,
  Value<bool> syncPending,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$LocalDecksTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDecksTable> {
  $$LocalDecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get srsSettingsJson => $composableBuilder(
      column: $table.srsSettingsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceDeckId => $composableBuilder(
      column: $table.sourceDeckId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boardId => $composableBuilder(
      column: $table.boardId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boardTitle => $composableBuilder(
      column: $table.boardTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipientMode => $composableBuilder(
      column: $table.recipientMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get canEdit => $composableBuilder(
      column: $table.canEdit, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOwner => $composableBuilder(
      column: $table.isOwner, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accessRole => $composableBuilder(
      column: $table.accessRole, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get membersPreviewJson => $composableBuilder(
      column: $table.membersPreviewJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get syncPending => $composableBuilder(
      column: $table.syncPending, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalDecksTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDecksTable> {
  $$LocalDecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get srsSettingsJson => $composableBuilder(
      column: $table.srsSettingsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceDeckId => $composableBuilder(
      column: $table.sourceDeckId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boardId => $composableBuilder(
      column: $table.boardId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boardTitle => $composableBuilder(
      column: $table.boardTitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipientMode => $composableBuilder(
      column: $table.recipientMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get canEdit => $composableBuilder(
      column: $table.canEdit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOwner => $composableBuilder(
      column: $table.isOwner, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accessRole => $composableBuilder(
      column: $table.accessRole, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get membersPreviewJson => $composableBuilder(
      column: $table.membersPreviewJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get syncPending => $composableBuilder(
      column: $table.syncPending, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalDecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDecksTable> {
  $$LocalDecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get srsSettingsJson => $composableBuilder(
      column: $table.srsSettingsJson, builder: (column) => column);

  GeneratedColumn<String> get sourceDeckId => $composableBuilder(
      column: $table.sourceDeckId, builder: (column) => column);

  GeneratedColumn<String> get boardId =>
      $composableBuilder(column: $table.boardId, builder: (column) => column);

  GeneratedColumn<String> get boardTitle => $composableBuilder(
      column: $table.boardTitle, builder: (column) => column);

  GeneratedColumn<String> get recipientMode => $composableBuilder(
      column: $table.recipientMode, builder: (column) => column);

  GeneratedColumn<bool> get canEdit =>
      $composableBuilder(column: $table.canEdit, builder: (column) => column);

  GeneratedColumn<bool> get isOwner =>
      $composableBuilder(column: $table.isOwner, builder: (column) => column);

  GeneratedColumn<String> get accessRole => $composableBuilder(
      column: $table.accessRole, builder: (column) => column);

  GeneratedColumn<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => column);

  GeneratedColumn<String> get membersPreviewJson => $composableBuilder(
      column: $table.membersPreviewJson, builder: (column) => column);

  GeneratedColumn<bool> get syncPending => $composableBuilder(
      column: $table.syncPending, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalDecksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalDecksTable,
    LocalDeck,
    $$LocalDecksTableFilterComposer,
    $$LocalDecksTableOrderingComposer,
    $$LocalDecksTableAnnotationComposer,
    $$LocalDecksTableCreateCompanionBuilder,
    $$LocalDecksTableUpdateCompanionBuilder,
    (LocalDeck, BaseReferences<_$AppDatabase, $LocalDecksTable, LocalDeck>),
    LocalDeck,
    PrefetchHooks Function()> {
  $$LocalDecksTableTableManager(_$AppDatabase db, $LocalDecksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> ownerId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String> srsSettingsJson = const Value.absent(),
            Value<String?> sourceDeckId = const Value.absent(),
            Value<String?> boardId = const Value.absent(),
            Value<String?> boardTitle = const Value.absent(),
            Value<String> recipientMode = const Value.absent(),
            Value<bool> canEdit = const Value.absent(),
            Value<bool> isOwner = const Value.absent(),
            Value<String> accessRole = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<String> membersPreviewJson = const Value.absent(),
            Value<bool> syncPending = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalDecksCompanion(
            id: id,
            kind: kind,
            ownerId: ownerId,
            title: title,
            description: description,
            language: language,
            srsSettingsJson: srsSettingsJson,
            sourceDeckId: sourceDeckId,
            boardId: boardId,
            boardTitle: boardTitle,
            recipientMode: recipientMode,
            canEdit: canEdit,
            isOwner: isOwner,
            accessRole: accessRole,
            memberCount: memberCount,
            membersPreviewJson: membersPreviewJson,
            syncPending: syncPending,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String kind,
            required String ownerId,
            required String title,
            Value<String> description = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String> srsSettingsJson = const Value.absent(),
            Value<String?> sourceDeckId = const Value.absent(),
            Value<String?> boardId = const Value.absent(),
            Value<String?> boardTitle = const Value.absent(),
            Value<String> recipientMode = const Value.absent(),
            Value<bool> canEdit = const Value.absent(),
            Value<bool> isOwner = const Value.absent(),
            Value<String> accessRole = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<String> membersPreviewJson = const Value.absent(),
            Value<bool> syncPending = const Value.absent(),
            required int updatedAt,
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalDecksCompanion.insert(
            id: id,
            kind: kind,
            ownerId: ownerId,
            title: title,
            description: description,
            language: language,
            srsSettingsJson: srsSettingsJson,
            sourceDeckId: sourceDeckId,
            boardId: boardId,
            boardTitle: boardTitle,
            recipientMode: recipientMode,
            canEdit: canEdit,
            isOwner: isOwner,
            accessRole: accessRole,
            memberCount: memberCount,
            membersPreviewJson: membersPreviewJson,
            syncPending: syncPending,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalDecksTable, LocalDeck>(table),
                    BaseReferences<_$AppDatabase, $LocalDecksTable, LocalDeck>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalDecksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalDecksTable,
    LocalDeck,
    $$LocalDecksTableFilterComposer,
    $$LocalDecksTableOrderingComposer,
    $$LocalDecksTableAnnotationComposer,
    $$LocalDecksTableCreateCompanionBuilder,
    $$LocalDecksTableUpdateCompanionBuilder,
    (LocalDeck, BaseReferences<_$AppDatabase, $LocalDecksTable, LocalDeck>),
    LocalDeck,
    PrefetchHooks Function()>;
typedef $$LocalCardsTableCreateCompanionBuilder = LocalCardsCompanion Function({
  required String id,
  required String deckId,
  required String front,
  required String back,
  Value<String> example,
  Value<int> position,
  Value<bool> syncPending,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalCardsTableUpdateCompanionBuilder = LocalCardsCompanion Function({
  Value<String> id,
  Value<String> deckId,
  Value<String> front,
  Value<String> back,
  Value<String> example,
  Value<int> position,
  Value<bool> syncPending,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$LocalCardsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCardsTable> {
  $$LocalCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deckId => $composableBuilder(
      column: $table.deckId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get front => $composableBuilder(
      column: $table.front, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get back => $composableBuilder(
      column: $table.back, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get example => $composableBuilder(
      column: $table.example, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get syncPending => $composableBuilder(
      column: $table.syncPending, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCardsTable> {
  $$LocalCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deckId => $composableBuilder(
      column: $table.deckId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get front => $composableBuilder(
      column: $table.front, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get back => $composableBuilder(
      column: $table.back, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get example => $composableBuilder(
      column: $table.example, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get syncPending => $composableBuilder(
      column: $table.syncPending, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCardsTable> {
  $$LocalCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deckId =>
      $composableBuilder(column: $table.deckId, builder: (column) => column);

  GeneratedColumn<String> get front =>
      $composableBuilder(column: $table.front, builder: (column) => column);

  GeneratedColumn<String> get back =>
      $composableBuilder(column: $table.back, builder: (column) => column);

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get syncPending => $composableBuilder(
      column: $table.syncPending, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalCardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalCardsTable,
    LocalCard,
    $$LocalCardsTableFilterComposer,
    $$LocalCardsTableOrderingComposer,
    $$LocalCardsTableAnnotationComposer,
    $$LocalCardsTableCreateCompanionBuilder,
    $$LocalCardsTableUpdateCompanionBuilder,
    (LocalCard, BaseReferences<_$AppDatabase, $LocalCardsTable, LocalCard>),
    LocalCard,
    PrefetchHooks Function()> {
  $$LocalCardsTableTableManager(_$AppDatabase db, $LocalCardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> deckId = const Value.absent(),
            Value<String> front = const Value.absent(),
            Value<String> back = const Value.absent(),
            Value<String> example = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<bool> syncPending = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCardsCompanion(
            id: id,
            deckId: deckId,
            front: front,
            back: back,
            example: example,
            position: position,
            syncPending: syncPending,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String deckId,
            required String front,
            required String back,
            Value<String> example = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<bool> syncPending = const Value.absent(),
            required int updatedAt,
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCardsCompanion.insert(
            id: id,
            deckId: deckId,
            front: front,
            back: back,
            example: example,
            position: position,
            syncPending: syncPending,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalCardsTable, LocalCard>(table),
                    BaseReferences<_$AppDatabase, $LocalCardsTable, LocalCard>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalCardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalCardsTable,
    LocalCard,
    $$LocalCardsTableFilterComposer,
    $$LocalCardsTableOrderingComposer,
    $$LocalCardsTableAnnotationComposer,
    $$LocalCardsTableCreateCompanionBuilder,
    $$LocalCardsTableUpdateCompanionBuilder,
    (LocalCard, BaseReferences<_$AppDatabase, $LocalCardsTable, LocalCard>),
    LocalCard,
    PrefetchHooks Function()>;
typedef $$LocalProgressTableCreateCompanionBuilder = LocalProgressCompanion
    Function({
  required String cardId,
  required String ownerId,
  Value<String> state,
  required int dueAt,
  Value<double> intervalDays,
  Value<double> easeFactor,
  Value<int> reps,
  Value<int> lapses,
  Value<int> easyStreak,
  Value<bool> learned,
  Value<bool> learnedSyncPending,
  Value<int?> lastReviewedAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$LocalProgressTableUpdateCompanionBuilder = LocalProgressCompanion
    Function({
  Value<String> cardId,
  Value<String> ownerId,
  Value<String> state,
  Value<int> dueAt,
  Value<double> intervalDays,
  Value<double> easeFactor,
  Value<int> reps,
  Value<int> lapses,
  Value<int> easyStreak,
  Value<bool> learned,
  Value<bool> learnedSyncPending,
  Value<int?> lastReviewedAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$LocalProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LocalProgressTable> {
  $$LocalProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lapses => $composableBuilder(
      column: $table.lapses, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get easyStreak => $composableBuilder(
      column: $table.easyStreak, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get learned => $composableBuilder(
      column: $table.learned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get learnedSyncPending => $composableBuilder(
      column: $table.learnedSyncPending,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalProgressTable> {
  $$LocalProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dueAt => $composableBuilder(
      column: $table.dueAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get intervalDays => $composableBuilder(
      column: $table.intervalDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lapses => $composableBuilder(
      column: $table.lapses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get easyStreak => $composableBuilder(
      column: $table.easyStreak, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get learned => $composableBuilder(
      column: $table.learned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get learnedSyncPending => $composableBuilder(
      column: $table.learnedSyncPending,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalProgressTable> {
  $$LocalProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<double> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => column);

  GeneratedColumn<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get easyStreak => $composableBuilder(
      column: $table.easyStreak, builder: (column) => column);

  GeneratedColumn<bool> get learned =>
      $composableBuilder(column: $table.learned, builder: (column) => column);

  GeneratedColumn<bool> get learnedSyncPending => $composableBuilder(
      column: $table.learnedSyncPending, builder: (column) => column);

  GeneratedColumn<int> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalProgressTable,
    LocalProgressData,
    $$LocalProgressTableFilterComposer,
    $$LocalProgressTableOrderingComposer,
    $$LocalProgressTableAnnotationComposer,
    $$LocalProgressTableCreateCompanionBuilder,
    $$LocalProgressTableUpdateCompanionBuilder,
    (
      LocalProgressData,
      BaseReferences<_$AppDatabase, $LocalProgressTable, LocalProgressData>
    ),
    LocalProgressData,
    PrefetchHooks Function()> {
  $$LocalProgressTableTableManager(_$AppDatabase db, $LocalProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> cardId = const Value.absent(),
            Value<String> ownerId = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<int> dueAt = const Value.absent(),
            Value<double> intervalDays = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> reps = const Value.absent(),
            Value<int> lapses = const Value.absent(),
            Value<int> easyStreak = const Value.absent(),
            Value<bool> learned = const Value.absent(),
            Value<bool> learnedSyncPending = const Value.absent(),
            Value<int?> lastReviewedAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalProgressCompanion(
            cardId: cardId,
            ownerId: ownerId,
            state: state,
            dueAt: dueAt,
            intervalDays: intervalDays,
            easeFactor: easeFactor,
            reps: reps,
            lapses: lapses,
            easyStreak: easyStreak,
            learned: learned,
            learnedSyncPending: learnedSyncPending,
            lastReviewedAt: lastReviewedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String cardId,
            required String ownerId,
            Value<String> state = const Value.absent(),
            required int dueAt,
            Value<double> intervalDays = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> reps = const Value.absent(),
            Value<int> lapses = const Value.absent(),
            Value<int> easyStreak = const Value.absent(),
            Value<bool> learned = const Value.absent(),
            Value<bool> learnedSyncPending = const Value.absent(),
            Value<int?> lastReviewedAt = const Value.absent(),
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalProgressCompanion.insert(
            cardId: cardId,
            ownerId: ownerId,
            state: state,
            dueAt: dueAt,
            intervalDays: intervalDays,
            easeFactor: easeFactor,
            reps: reps,
            lapses: lapses,
            easyStreak: easyStreak,
            learned: learned,
            learnedSyncPending: learnedSyncPending,
            lastReviewedAt: lastReviewedAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalProgressTable, LocalProgressData>(table),
                    BaseReferences<_$AppDatabase, $LocalProgressTable,
                        LocalProgressData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalProgressTable,
    LocalProgressData,
    $$LocalProgressTableFilterComposer,
    $$LocalProgressTableOrderingComposer,
    $$LocalProgressTableAnnotationComposer,
    $$LocalProgressTableCreateCompanionBuilder,
    $$LocalProgressTableUpdateCompanionBuilder,
    (
      LocalProgressData,
      BaseReferences<_$AppDatabase, $LocalProgressTable, LocalProgressData>
    ),
    LocalProgressData,
    PrefetchHooks Function()>;
typedef $$LocalReviewLogsTableCreateCompanionBuilder = LocalReviewLogsCompanion
    Function({
  required String id,
  required String ownerId,
  required String cardId,
  required int rating,
  required int reviewedAt,
  Value<bool> synced,
  Value<int> rowid,
});
typedef $$LocalReviewLogsTableUpdateCompanionBuilder = LocalReviewLogsCompanion
    Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> cardId,
  Value<int> rating,
  Value<int> reviewedAt,
  Value<bool> synced,
  Value<int> rowid,
});

class $$LocalReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalReviewLogsTable> {
  $$LocalReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnFilters(column));
}

class $$LocalReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalReviewLogsTable> {
  $$LocalReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardId => $composableBuilder(
      column: $table.cardId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnOrderings(column));
}

class $$LocalReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalReviewLogsTable> {
  $$LocalReviewLogsTableAnnotationComposer({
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

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<int> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$LocalReviewLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalReviewLogsTable,
    LocalReviewLog,
    $$LocalReviewLogsTableFilterComposer,
    $$LocalReviewLogsTableOrderingComposer,
    $$LocalReviewLogsTableAnnotationComposer,
    $$LocalReviewLogsTableCreateCompanionBuilder,
    $$LocalReviewLogsTableUpdateCompanionBuilder,
    (
      LocalReviewLog,
      BaseReferences<_$AppDatabase, $LocalReviewLogsTable, LocalReviewLog>
    ),
    LocalReviewLog,
    PrefetchHooks Function()> {
  $$LocalReviewLogsTableTableManager(
      _$AppDatabase db, $LocalReviewLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ownerId = const Value.absent(),
            Value<String> cardId = const Value.absent(),
            Value<int> rating = const Value.absent(),
            Value<int> reviewedAt = const Value.absent(),
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalReviewLogsCompanion(
            id: id,
            ownerId: ownerId,
            cardId: cardId,
            rating: rating,
            reviewedAt: reviewedAt,
            synced: synced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ownerId,
            required String cardId,
            required int rating,
            required int reviewedAt,
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalReviewLogsCompanion.insert(
            id: id,
            ownerId: ownerId,
            cardId: cardId,
            rating: rating,
            reviewedAt: reviewedAt,
            synced: synced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalReviewLogsTable, LocalReviewLog>(table),
                    BaseReferences<_$AppDatabase, $LocalReviewLogsTable,
                        LocalReviewLog>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalReviewLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalReviewLogsTable,
    LocalReviewLog,
    $$LocalReviewLogsTableFilterComposer,
    $$LocalReviewLogsTableOrderingComposer,
    $$LocalReviewLogsTableAnnotationComposer,
    $$LocalReviewLogsTableCreateCompanionBuilder,
    $$LocalReviewLogsTableUpdateCompanionBuilder,
    (
      LocalReviewLog,
      BaseReferences<_$AppDatabase, $LocalReviewLogsTable, LocalReviewLog>
    ),
    LocalReviewLog,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalDecksTableTableManager get localDecks =>
      $$LocalDecksTableTableManager(_db, _db.localDecks);
  $$LocalCardsTableTableManager get localCards =>
      $$LocalCardsTableTableManager(_db, _db.localCards);
  $$LocalProgressTableTableManager get localProgress =>
      $$LocalProgressTableTableManager(_db, _db.localProgress);
  $$LocalReviewLogsTableTableManager get localReviewLogs =>
      $$LocalReviewLogsTableTableManager(_db, _db.localReviewLogs);
}
