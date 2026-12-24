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
import 'package:intelli_homemaker_client/src/protocol/protocol.dart'
    as _ihwr3b3k;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../app_user.dart' as _idvj5ju0;
import '../family_group.dart' as _iysz9p84;

/// Cuộc trò chuyện với trợ lý bếp, thuộc một người dùng và một gia đình.
abstract class AssistantConversation
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantConversation._({
    this.id,
    required this.appUserId,
    this.appUser,
    required this.familyGroupId,
    this.familyGroup,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AssistantConversation({
    _isc.UuidValue? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    required _isc.UuidValue familyGroupId,
    _iysz9p84.FamilyGroup? familyGroup,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AssistantConversationImpl;

  factory AssistantConversation.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantConversation(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_idvj5ju0.AppUser>(
              jsonSerialization['appUser'],
            ),
      familyGroupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyGroupId'],
      ),
      familyGroup: jsonSerialization['familyGroup'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_iysz9p84.FamilyGroup>(
              jsonSerialization['familyGroup'],
            ),
      title: jsonSerialization['title'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  int appUserId;

  _idvj5ju0.AppUser? appUser;

  _isc.UuidValue familyGroupId;

  _iysz9p84.FamilyGroup? familyGroup;

  String title;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [AssistantConversation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantConversation copyWith({
    _isc.UuidValue? id,
    int? appUserId,
    _idvj5ju0.AppUser? appUser,
    _isc.UuidValue? familyGroupId,
    _iysz9p84.FamilyGroup? familyGroup,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantConversation',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJson(),
      'title': title,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantConversation',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJsonForProtocol(),
      'title': title,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantConversationImpl extends AssistantConversation {
  _AssistantConversationImpl({
    _isc.UuidValue? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    required _isc.UuidValue familyGroupId,
    _iysz9p84.FamilyGroup? familyGroup,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         familyGroupId: familyGroupId,
         familyGroup: familyGroup,
         title: title,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AssistantConversation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantConversation copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    _isc.UuidValue? familyGroupId,
    Object? familyGroup = _Undefined,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AssistantConversation(
      id: id is _isc.UuidValue? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _idvj5ju0.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      familyGroupId: familyGroupId ?? this.familyGroupId,
      familyGroup: familyGroup is _iysz9p84.FamilyGroup?
          ? familyGroup
          : this.familyGroup?.copyWith(),
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
