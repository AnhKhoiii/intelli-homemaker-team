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

abstract class AiConsent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AiConsent._({
    this.id,
    required this.appUserId,
    this.appUser,
    required this.version,
    required this.consentedAt,
    this.revokedAt,
    String? recipientId,
  }) : recipientId = recipientId ?? 'gemini';

  factory AiConsent({
    _isc.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required int version,
    required DateTime consentedAt,
    DateTime? revokedAt,
    String? recipientId,
  }) = _AiConsentImpl;

  factory AiConsent.fromJson(Map<String, dynamic> jsonSerialization) {
    return AiConsent(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      version: jsonSerialization['version'] as int,
      consentedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['consentedAt'],
      ),
      revokedAt: jsonSerialization['revokedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['revokedAt']),
      recipientId: jsonSerialization['recipientId'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  int version;

  DateTime consentedAt;

  DateTime? revokedAt;

  String recipientId;

  /// Returns a shallow copy of this [AiConsent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AiConsent copyWith({
    _isc.UuidValue? id,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    int? version,
    DateTime? consentedAt,
    DateTime? revokedAt,
    String? recipientId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AiConsent',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'version': version,
      'consentedAt': consentedAt.toJson(),
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
      'recipientId': recipientId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AiConsent',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'version': version,
      'consentedAt': consentedAt.toJson(),
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
      'recipientId': recipientId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AiConsentImpl extends AiConsent {
  _AiConsentImpl({
    _isc.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required int version,
    required DateTime consentedAt,
    DateTime? revokedAt,
    String? recipientId,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         version: version,
         consentedAt: consentedAt,
         revokedAt: revokedAt,
         recipientId: recipientId,
       );

  /// Returns a shallow copy of this [AiConsent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AiConsent copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    int? version,
    DateTime? consentedAt,
    Object? revokedAt = _Undefined,
    String? recipientId,
  }) {
    return AiConsent(
      id: id is _isc.UuidValue? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      version: version ?? this.version,
      consentedAt: consentedAt ?? this.consentedAt,
      revokedAt: revokedAt is DateTime? ? revokedAt : this.revokedAt,
      recipientId: recipientId ?? this.recipientId,
    );
  }
}
