/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Tóm tắt một cuộc trò chuyện để hiện trong danh sách.
abstract class AssistantConversationSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantConversationSummary._({
    required this.id,
    required this.title,
    required this.updatedAt,
  });

  factory AssistantConversationSummary({
    required _isc.UuidValue id,
    required String title,
    required DateTime updatedAt,
  }) = _AssistantConversationSummaryImpl;

  factory AssistantConversationSummary.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantConversationSummary(
      id: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      title: jsonSerialization['title'] as String,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  _isc.UuidValue id;

  String title;

  DateTime updatedAt;

  /// Returns a shallow copy of this [AssistantConversationSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantConversationSummary copyWith({
    _isc.UuidValue? id,
    String? title,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantConversationSummary',
      'id': id.toJson(),
      'title': title,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantConversationSummary',
      'id': id.toJson(),
      'title': title,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AssistantConversationSummaryImpl extends AssistantConversationSummary {
  _AssistantConversationSummaryImpl({
    required _isc.UuidValue id,
    required String title,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         title: title,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AssistantConversationSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantConversationSummary copyWith({
    _isc.UuidValue? id,
    String? title,
    DateTime? updatedAt,
  }) {
    return AssistantConversationSummary(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
