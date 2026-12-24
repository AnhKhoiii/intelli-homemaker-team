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

/// Số lượt hỏi trợ lý của một người trong một ngày. Không lưu nội dung.
abstract class AssistantDailyUsage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantDailyUsage._({
    this.id,
    required this.appUserId,
    this.appUser,
    required this.usageDate,
    required this.usedCount,
  });

  factory AssistantDailyUsage({
    _isc.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required String usageDate,
    required int usedCount,
  }) = _AssistantDailyUsageImpl;

  factory AssistantDailyUsage.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantDailyUsage(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      usageDate: jsonSerialization['usageDate'] as String,
      usedCount: jsonSerialization['usedCount'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  /// Ngày theo giờ Việt Nam, dạng yyyy-MM-dd.
  String usageDate;

  /// Số lượt đang giữ chỗ hoặc đã dùng. Tên count bị Serverpod giữ riêng.
  int usedCount;

  /// Returns a shallow copy of this [AssistantDailyUsage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantDailyUsage copyWith({
    _isc.UuidValue? id,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    String? usageDate,
    int? usedCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantDailyUsage',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'usageDate': usageDate,
      'usedCount': usedCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantDailyUsage',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'usageDate': usageDate,
      'usedCount': usedCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantDailyUsageImpl extends AssistantDailyUsage {
  _AssistantDailyUsageImpl({
    _isc.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required String usageDate,
    required int usedCount,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         usageDate: usageDate,
         usedCount: usedCount,
       );

  /// Returns a shallow copy of this [AssistantDailyUsage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantDailyUsage copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    String? usageDate,
    int? usedCount,
  }) {
    return AssistantDailyUsage(
      id: id is _isc.UuidValue? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      usageDate: usageDate ?? this.usageDate,
      usedCount: usedCount ?? this.usedCount,
    );
  }
}
