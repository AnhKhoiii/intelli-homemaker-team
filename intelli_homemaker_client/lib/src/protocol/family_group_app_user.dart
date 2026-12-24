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
import 'app_user.dart' as _i2j2xfrn;
import 'family_group.dart' as _i7t9z3g1;

abstract class FamilyGroupAppUser
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FamilyGroupAppUser._({
    this.id,
    required this.familyGroupId,
    this.familyGroup,
    required this.appUserId,
    this.appUser,
    this.createdAt,
    this.displayName,
    this.userName,
    this.email,
  });

  factory FamilyGroupAppUser({
    _isc.UuidValue? id,
    required _isc.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
    String? displayName,
    String? userName,
    String? email,
  }) = _FamilyGroupAppUserImpl;

  factory FamilyGroupAppUser.fromJson(Map<String, dynamic> jsonSerialization) {
    return FamilyGroupAppUser(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      familyGroupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyGroupId'],
      ),
      familyGroup: jsonSerialization['familyGroup'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['familyGroup'],
            ),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      displayName: jsonSerialization['displayName'] as String?,
      userName: jsonSerialization['userName'] as String?,
      email: jsonSerialization['email'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue familyGroupId;

  _i7t9z3g1.FamilyGroup? familyGroup;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  DateTime? createdAt;

  String? displayName;

  String? userName;

  String? email;

  /// Returns a shallow copy of this [FamilyGroupAppUser]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FamilyGroupAppUser copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
    String? displayName,
    String? userName,
    String? email,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FamilyGroupAppUser',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (displayName != null) 'displayName': displayName,
      if (userName != null) 'userName': userName,
      if (email != null) 'email': email,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FamilyGroupAppUser',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJsonForProtocol(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (displayName != null) 'displayName': displayName,
      if (userName != null) 'userName': userName,
      if (email != null) 'email': email,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FamilyGroupAppUserImpl extends FamilyGroupAppUser {
  _FamilyGroupAppUserImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
    String? displayName,
    String? userName,
    String? email,
  }) : super._(
         id: id,
         familyGroupId: familyGroupId,
         familyGroup: familyGroup,
         appUserId: appUserId,
         appUser: appUser,
         createdAt: createdAt,
         displayName: displayName,
         userName: userName,
         email: email,
       );

  /// Returns a shallow copy of this [FamilyGroupAppUser]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FamilyGroupAppUser copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? familyGroupId,
    Object? familyGroup = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    Object? createdAt = _Undefined,
    Object? displayName = _Undefined,
    Object? userName = _Undefined,
    Object? email = _Undefined,
  }) {
    return FamilyGroupAppUser(
      id: id is _isc.UuidValue? ? id : this.id,
      familyGroupId: familyGroupId ?? this.familyGroupId,
      familyGroup: familyGroup is _i7t9z3g1.FamilyGroup?
          ? familyGroup
          : this.familyGroup?.copyWith(),
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
      displayName: displayName is String? ? displayName : this.displayName,
      userName: userName is String? ? userName : this.userName,
      email: email is String? ? email : this.email,
    );
  }
}
