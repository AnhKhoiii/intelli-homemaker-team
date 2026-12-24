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

/// Cài đặt trợ lý AI theo tài khoản.
abstract class AssistantSettings
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantSettings._({
    this.id,
    required this.appUserId,
    this.appUser,
    bool? allowUnsavedMealPlan,
    required this.updatedAt,
  }) : allowUnsavedMealPlan = allowUnsavedMealPlan ?? false;

  factory AssistantSettings({
    int? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    bool? allowUnsavedMealPlan,
    required DateTime updatedAt,
  }) = _AssistantSettingsImpl;

  factory AssistantSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantSettings(
      id: jsonSerialization['id'] as int?,
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_idvj5ju0.AppUser>(
              jsonSerialization['appUser'],
            ),
      allowUnsavedMealPlan: jsonSerialization['allowUnsavedMealPlan'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['allowUnsavedMealPlan'],
            ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int appUserId;

  _idvj5ju0.AppUser? appUser;

  bool allowUnsavedMealPlan;

  DateTime updatedAt;

  /// Returns a shallow copy of this [AssistantSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantSettings copyWith({
    int? id,
    int? appUserId,
    _idvj5ju0.AppUser? appUser,
    bool? allowUnsavedMealPlan,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantSettings',
      if (id != null) 'id': id,
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'allowUnsavedMealPlan': allowUnsavedMealPlan,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantSettings',
      if (id != null) 'id': id,
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'allowUnsavedMealPlan': allowUnsavedMealPlan,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantSettingsImpl extends AssistantSettings {
  _AssistantSettingsImpl({
    int? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    bool? allowUnsavedMealPlan,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         allowUnsavedMealPlan: allowUnsavedMealPlan,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AssistantSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantSettings copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    bool? allowUnsavedMealPlan,
    DateTime? updatedAt,
  }) {
    return AssistantSettings(
      id: id is int? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _idvj5ju0.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      allowUnsavedMealPlan: allowUnsavedMealPlan ?? this.allowUnsavedMealPlan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
