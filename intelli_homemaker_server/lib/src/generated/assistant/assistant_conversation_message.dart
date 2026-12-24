/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:intelli_homemaker_server/src/generated/protocol.dart'
    as _i6dd99fd;
import 'package:serverpod/serverpod.dart' as _is;
import '../assistant/assistant_conversation.dart' as _ix0ywfho;
import '../assistant/assistant_role.dart' as _i5olt3ik;
import '../assistant/meal_suggestion.dart' as _iz84llzm;

/// Một tin nhắn trong cuộc trò chuyện với trợ lý bếp.
abstract class AssistantConversationMessage
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  AssistantConversationMessage._({
    this.id,
    required this.conversationId,
    this.conversation,
    required this.role,
    required this.text,
    required this.suggestions,
    required this.allergyApplied,
    required this.createdAt,
  });

  factory AssistantConversationMessage({
    _is.UuidValue? id,
    required _is.UuidValue conversationId,
    _ix0ywfho.AssistantConversation? conversation,
    required _i5olt3ik.AssistantRole role,
    required String text,
    required List<_iz84llzm.MealSuggestion> suggestions,
    required bool allergyApplied,
    required DateTime createdAt,
  }) = _AssistantConversationMessageImpl;

  factory AssistantConversationMessage.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantConversationMessage(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      conversationId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['conversationId'],
      ),
      conversation: jsonSerialization['conversation'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_ix0ywfho.AssistantConversation>(
              jsonSerialization['conversation'],
            ),
      role: _i5olt3ik.AssistantRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
      text: jsonSerialization['text'] as String,
      suggestions: _i6dd99fd.Protocol()
          .deserialize<List<_iz84llzm.MealSuggestion>>(
            jsonSerialization['suggestions'],
          ),
      allergyApplied: _is.BoolJsonExtension.fromJson(
        jsonSerialization['allergyApplied'],
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = AssistantConversationMessageTable();

  static const db = AssistantConversationMessageRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue conversationId;

  _ix0ywfho.AssistantConversation? conversation;

  _i5olt3ik.AssistantRole role;

  String text;

  List<_iz84llzm.MealSuggestion> suggestions;

  bool allergyApplied;

  DateTime createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [AssistantConversationMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantConversationMessage copyWith({
    _is.UuidValue? id,
    _is.UuidValue? conversationId,
    _ix0ywfho.AssistantConversation? conversation,
    _i5olt3ik.AssistantRole? role,
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantConversationMessage',
      if (id != null) 'id': id?.toJson(),
      'conversationId': conversationId.toJson(),
      if (conversation != null) 'conversation': conversation?.toJson(),
      'role': role.toJson(),
      'text': text,
      'suggestions': suggestions.toJson(valueToJson: (v) => v.toJson()),
      'allergyApplied': allergyApplied,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantConversationMessage',
      if (id != null) 'id': id?.toJson(),
      'conversationId': conversationId.toJson(),
      if (conversation != null)
        'conversation': conversation?.toJsonForProtocol(),
      'role': role.toJson(),
      'text': text,
      'suggestions': suggestions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'allergyApplied': allergyApplied,
      'createdAt': createdAt.toJson(),
    };
  }

  static AssistantConversationMessageInclude include({
    _ix0ywfho.AssistantConversationInclude? conversation,
  }) {
    return AssistantConversationMessageInclude._(conversation: conversation);
  }

  static AssistantConversationMessageIncludeList includeList({
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantConversationMessageTable>? orderBy,
    _is.OrderByListBuilder<AssistantConversationMessageTable>? orderByList,
    AssistantConversationMessageInclude? include,
  }) {
    return AssistantConversationMessageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantConversationMessage.t),
      orderByList: orderByList?.call(AssistantConversationMessage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantConversationMessageImpl extends AssistantConversationMessage {
  _AssistantConversationMessageImpl({
    _is.UuidValue? id,
    required _is.UuidValue conversationId,
    _ix0ywfho.AssistantConversation? conversation,
    required _i5olt3ik.AssistantRole role,
    required String text,
    required List<_iz84llzm.MealSuggestion> suggestions,
    required bool allergyApplied,
    required DateTime createdAt,
  }) : super._(
         id: id,
         conversationId: conversationId,
         conversation: conversation,
         role: role,
         text: text,
         suggestions: suggestions,
         allergyApplied: allergyApplied,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AssistantConversationMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistantConversationMessage copyWith({
    Object? id = _Undefined,
    _is.UuidValue? conversationId,
    Object? conversation = _Undefined,
    _i5olt3ik.AssistantRole? role,
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    DateTime? createdAt,
  }) {
    return AssistantConversationMessage(
      id: id is _is.UuidValue? ? id : this.id,
      conversationId: conversationId ?? this.conversationId,
      conversation: conversation is _ix0ywfho.AssistantConversation?
          ? conversation
          : this.conversation?.copyWith(),
      role: role ?? this.role,
      text: text ?? this.text,
      suggestions:
          suggestions ?? this.suggestions.map((e0) => e0.copyWith()).toList(),
      allergyApplied: allergyApplied ?? this.allergyApplied,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AssistantConversationMessageUpdateTable
    extends _is.UpdateTable<AssistantConversationMessageTable> {
  AssistantConversationMessageUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> conversationId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.conversationId,
    value,
  );

  _is.ColumnValue<_i5olt3ik.AssistantRole, _i5olt3ik.AssistantRole> role(
    _i5olt3ik.AssistantRole value,
  ) => _is.ColumnValue(
    table.role,
    value,
  );

  _is.ColumnValue<String, String> text(String value) => _is.ColumnValue(
    table.text,
    value,
  );

  _is.ColumnValue<
    List<_iz84llzm.MealSuggestion>,
    List<_iz84llzm.MealSuggestion>
  >
  suggestions(List<_iz84llzm.MealSuggestion> value) => _is.ColumnValue(
    table.suggestions,
    value,
  );

  _is.ColumnValue<bool, bool> allergyApplied(bool value) => _is.ColumnValue(
    table.allergyApplied,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class AssistantConversationMessageTable extends _is.Table<_is.UuidValue?> {
  AssistantConversationMessageTable({super.tableRelation})
    : super(tableName: 'assistant_conversation_message') {
    updateTable = AssistantConversationMessageUpdateTable(this);
    conversationId = _is.ColumnUuid(
      'conversationId',
      this,
    );
    role = _is.ColumnEnum(
      'role',
      this,
      _is.EnumSerialization.byName,
    );
    text = _is.ColumnString(
      'text',
      this,
    );
    suggestions = _is.ColumnSerializable<List<_iz84llzm.MealSuggestion>>(
      'suggestions',
      this,
    );
    allergyApplied = _is.ColumnBool(
      'allergyApplied',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final AssistantConversationMessageUpdateTable updateTable;

  late final _is.ColumnUuid conversationId;

  _ix0ywfho.AssistantConversationTable? _conversation;

  late final _is.ColumnEnum<_i5olt3ik.AssistantRole> role;

  late final _is.ColumnString text;

  late final _is.ColumnSerializable<List<_iz84llzm.MealSuggestion>> suggestions;

  late final _is.ColumnBool allergyApplied;

  late final _is.ColumnDateTime createdAt;

  _ix0ywfho.AssistantConversationTable get conversation {
    if (_conversation != null) return _conversation!;
    _conversation = _is.createRelationTable(
      relationFieldName: 'conversation',
      field: AssistantConversationMessage.t.conversationId,
      foreignField: _ix0ywfho.AssistantConversation.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ix0ywfho.AssistantConversationTable(
            tableRelation: foreignTableRelation,
          ),
    );
    return _conversation!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    conversationId,
    role,
    text,
    suggestions,
    allergyApplied,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'conversation') {
      return conversation;
    }
    return null;
  }
}

class AssistantConversationMessageInclude extends _is.IncludeObject {
  AssistantConversationMessageInclude._({
    _ix0ywfho.AssistantConversationInclude? conversation,
  }) {
    _conversation = conversation;
  }

  _ix0ywfho.AssistantConversationInclude? _conversation;

  @override
  Map<String, _is.Include?> get includes => {'conversation': _conversation};

  @override
  _is.Table<_is.UuidValue?> get table => AssistantConversationMessage.t;
}

class AssistantConversationMessageIncludeList extends _is.IncludeList {
  AssistantConversationMessageIncludeList._({
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AssistantConversationMessage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => AssistantConversationMessage.t;
}

class AssistantConversationMessageRepository {
  const AssistantConversationMessageRepository._();

  final attachRow = const AssistantConversationMessageAttachRowRepository._();

  /// Returns a list of [AssistantConversationMessage]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<AssistantConversationMessage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantConversationMessageTable>? orderBy,
    _is.OrderByListBuilder<AssistantConversationMessageTable>? orderByList,
    _is.Transaction? transaction,
    AssistantConversationMessageInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AssistantConversationMessage>(
      where: where?.call(AssistantConversationMessage.t),
      orderBy: orderBy?.call(AssistantConversationMessage.t),
      orderByList: orderByList?.call(AssistantConversationMessage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AssistantConversationMessage] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<AssistantConversationMessage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? where,
    int? offset,
    _is.OrderByBuilder<AssistantConversationMessageTable>? orderBy,
    _is.OrderByListBuilder<AssistantConversationMessageTable>? orderByList,
    _is.Transaction? transaction,
    AssistantConversationMessageInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AssistantConversationMessage>(
      where: where?.call(AssistantConversationMessage.t),
      orderBy: orderBy?.call(AssistantConversationMessage.t),
      orderByList: orderByList?.call(AssistantConversationMessage.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AssistantConversationMessage] by its [id] or null if no such row exists.
  Future<AssistantConversationMessage?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    AssistantConversationMessageInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AssistantConversationMessage>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AssistantConversationMessage]s in the list and returns the inserted rows.
  ///
  /// The returned [AssistantConversationMessage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantConversationMessage>> insert(
    _is.DatabaseSession session,
    List<AssistantConversationMessage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AssistantConversationMessage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AssistantConversationMessage] and returns the inserted row.
  ///
  /// The returned [AssistantConversationMessage] will have its `id` field set.
  Future<AssistantConversationMessage> insertRow(
    _is.DatabaseSession session,
    AssistantConversationMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AssistantConversationMessage>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AssistantConversationMessage]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [AssistantConversationMessage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantConversationMessage>> upsert(
    _is.DatabaseSession session,
    List<AssistantConversationMessage> rows, {
    required _is.ColumnSelections<AssistantConversationMessageTable>
    conflictColumns,
    _is.ColumnSelections<AssistantConversationMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AssistantConversationMessage>(
      rows,
      conflictColumns: conflictColumns(AssistantConversationMessage.t),
      updateColumns: updateColumns?.call(AssistantConversationMessage.t),
      updateWhere: updateWhere?.call(AssistantConversationMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AssistantConversationMessage] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [AssistantConversationMessage] will have its `id` field set.
  Future<AssistantConversationMessage?> upsertRow(
    _is.DatabaseSession session,
    AssistantConversationMessage row, {
    required _is.ColumnSelections<AssistantConversationMessageTable>
    conflictColumns,
    _is.ColumnSelections<AssistantConversationMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AssistantConversationMessage>(
      row,
      conflictColumns: conflictColumns(AssistantConversationMessage.t),
      updateColumns: updateColumns?.call(AssistantConversationMessage.t),
      updateWhere: updateWhere?.call(AssistantConversationMessage.t),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantConversationMessage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantConversationMessage>> update(
    _is.DatabaseSession session,
    List<AssistantConversationMessage> rows, {
    _is.ColumnSelections<AssistantConversationMessageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AssistantConversationMessage>(
      rows,
      columns: columns?.call(AssistantConversationMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AssistantConversationMessage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AssistantConversationMessage> updateRow(
    _is.DatabaseSession session,
    AssistantConversationMessage row, {
    _is.ColumnSelections<AssistantConversationMessageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AssistantConversationMessage>(
      row,
      columns: columns?.call(AssistantConversationMessage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AssistantConversationMessage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AssistantConversationMessage?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<AssistantConversationMessageUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AssistantConversationMessage>(
      id,
      columnValues: columnValues(AssistantConversationMessage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantConversationMessage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantConversationMessage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AssistantConversationMessageUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AssistantConversationMessageTable>
    where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantConversationMessageTable>? orderBy,
    _is.OrderByListBuilder<AssistantConversationMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AssistantConversationMessage>(
      columnValues: columnValues(AssistantConversationMessage.t.updateTable),
      where: where(AssistantConversationMessage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantConversationMessage.t),
      orderByList: orderByList?.call(AssistantConversationMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AssistantConversationMessage]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantConversationMessage>> delete(
    _is.DatabaseSession session,
    List<AssistantConversationMessage> rows, {
    _is.OrderByBuilder<AssistantConversationMessageTable>? orderBy,
    _is.OrderByListBuilder<AssistantConversationMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AssistantConversationMessage>(
      rows,
      orderBy: orderBy?.call(AssistantConversationMessage.t),
      orderByList: orderByList?.call(AssistantConversationMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AssistantConversationMessage].
  Future<AssistantConversationMessage> deleteRow(
    _is.DatabaseSession session,
    AssistantConversationMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AssistantConversationMessage>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantConversationMessage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantConversationMessageTable>
    where,
    _is.OrderByBuilder<AssistantConversationMessageTable>? orderBy,
    _is.OrderByListBuilder<AssistantConversationMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AssistantConversationMessage>(
      where: where(AssistantConversationMessage.t),
      orderBy: orderBy?.call(AssistantConversationMessage.t),
      orderByList: orderByList?.call(AssistantConversationMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantConversationMessageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AssistantConversationMessage>(
      where: where?.call(AssistantConversationMessage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AssistantConversationMessage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantConversationMessageTable>
    where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AssistantConversationMessage>(
      where: where(AssistantConversationMessage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class AssistantConversationMessageAttachRowRepository {
  const AssistantConversationMessageAttachRowRepository._();

  /// Creates a relation between the given [AssistantConversationMessage] and [AssistantConversation]
  /// by setting the [AssistantConversationMessage]'s foreign key `conversationId` to refer to the [AssistantConversation].
  Future<void> conversation(
    _is.DatabaseSession session,
    AssistantConversationMessage assistantConversationMessage,
    _ix0ywfho.AssistantConversation conversation, {
    _is.Transaction? transaction,
  }) async {
    if (assistantConversationMessage.id == null) {
      throw ArgumentError.notNull('assistantConversationMessage.id');
    }
    if (conversation.id == null) {
      throw ArgumentError.notNull('conversation.id');
    }

    var $assistantConversationMessage = assistantConversationMessage.copyWith(
      conversationId: conversation.id,
    );
    await session.db.updateRow<AssistantConversationMessage>(
      $assistantConversationMessage,
      columns: [AssistantConversationMessage.t.conversationId],
      transaction: transaction,
    );
  }
}
