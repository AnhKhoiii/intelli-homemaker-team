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

/// Mỗi dòng là một lần xác nhận thay đổi tủ từ chat, dùng để chống ghi trùng.
/// `id` chính là `applyKey` do app tạo. Không lưu tên món hay nội dung chat.
abstract class FridgeChatApply
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeChatApply._({
    _isc.UuidValue? id,
    required this.appUserId,
    this.appUser,
    required this.familyId,
    this.family,
    required this.addedCount,
    required this.deductedCount,
    required this.removedCount,
    int? updatedCount,
    this.createdAt,
  }) : id = id ?? const _isc.Uuid().v7obj(),
       updatedCount = updatedCount ?? 0;

  factory FridgeChatApply({
    _isc.UuidValue? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    required _isc.UuidValue familyId,
    _iysz9p84.FamilyGroup? family,
    required int addedCount,
    required int deductedCount,
    required int removedCount,
    int? updatedCount,
    DateTime? createdAt,
  }) = _FridgeChatApplyImpl;

  factory FridgeChatApply.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeChatApply(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_idvj5ju0.AppUser>(
              jsonSerialization['appUser'],
            ),
      familyId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyId'],
      ),
      family: jsonSerialization['family'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_iysz9p84.FamilyGroup>(
              jsonSerialization['family'],
            ),
      addedCount: jsonSerialization['addedCount'] as int,
      deductedCount: jsonSerialization['deductedCount'] as int,
      removedCount: jsonSerialization['removedCount'] as int,
      updatedCount: jsonSerialization['updatedCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The id of the object.
  _isc.UuidValue id;

  int appUserId;

  _idvj5ju0.AppUser? appUser;

  _isc.UuidValue familyId;

  _iysz9p84.FamilyGroup? family;

  int addedCount;

  int deductedCount;

  int removedCount;

  int updatedCount;

  DateTime? createdAt;

  /// Returns a shallow copy of this [FridgeChatApply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeChatApply copyWith({
    _isc.UuidValue? id,
    int? appUserId,
    _idvj5ju0.AppUser? appUser,
    _isc.UuidValue? familyId,
    _iysz9p84.FamilyGroup? family,
    int? addedCount,
    int? deductedCount,
    int? removedCount,
    int? updatedCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChatApply',
      'id': id.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'familyId': familyId.toJson(),
      if (family != null) 'family': family?.toJson(),
      'addedCount': addedCount,
      'deductedCount': deductedCount,
      'removedCount': removedCount,
      'updatedCount': updatedCount,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChatApply',
      'id': id.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'familyId': familyId.toJson(),
      if (family != null) 'family': family?.toJsonForProtocol(),
      'addedCount': addedCount,
      'deductedCount': deductedCount,
      'removedCount': removedCount,
      'updatedCount': updatedCount,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeChatApplyImpl extends FridgeChatApply {
  _FridgeChatApplyImpl({
    _isc.UuidValue? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    required _isc.UuidValue familyId,
    _iysz9p84.FamilyGroup? family,
    required int addedCount,
    required int deductedCount,
    required int removedCount,
    int? updatedCount,
    DateTime? createdAt,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         familyId: familyId,
         family: family,
         addedCount: addedCount,
         deductedCount: deductedCount,
         removedCount: removedCount,
         updatedCount: updatedCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FridgeChatApply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeChatApply copyWith({
    _isc.UuidValue? id,
    int? appUserId,
    Object? appUser = _Undefined,
    _isc.UuidValue? familyId,
    Object? family = _Undefined,
    int? addedCount,
    int? deductedCount,
    int? removedCount,
    int? updatedCount,
    Object? createdAt = _Undefined,
  }) {
    return FridgeChatApply(
      id: id ?? this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _idvj5ju0.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      familyId: familyId ?? this.familyId,
      family: family is _iysz9p84.FamilyGroup?
          ? family
          : this.family?.copyWith(),
      addedCount: addedCount ?? this.addedCount,
      deductedCount: deductedCount ?? this.deductedCount,
      removedCount: removedCount ?? this.removedCount,
      updatedCount: updatedCount ?? this.updatedCount,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
