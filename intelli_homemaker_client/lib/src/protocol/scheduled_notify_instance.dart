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

abstract class ScheduledNotifyInstance
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScheduledNotifyInstance._({
    this.id,
    this.description,
    required this.targetId,
    this.target,
    this.scheduledAt,
    this.createdAt,
  });

  factory ScheduledNotifyInstance({
    _isc.UuidValue? id,
    String? description,
    required int targetId,
    _i2j2xfrn.AppUser? target,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) = _ScheduledNotifyInstanceImpl;

  factory ScheduledNotifyInstance.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ScheduledNotifyInstance(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      description: jsonSerialization['description'] as String?,
      targetId: jsonSerialization['targetId'] as int,
      target: jsonSerialization['target'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['target'],
            ),
      scheduledAt: jsonSerialization['scheduledAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['scheduledAt'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  String? description;

  int targetId;

  _i2j2xfrn.AppUser? target;

  DateTime? scheduledAt;

  DateTime? createdAt;

  /// Returns a shallow copy of this [ScheduledNotifyInstance]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScheduledNotifyInstance copyWith({
    _isc.UuidValue? id,
    String? description,
    int? targetId,
    _i2j2xfrn.AppUser? target,
    DateTime? scheduledAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScheduledNotifyInstance',
      if (id != null) 'id': id?.toJson(),
      if (description != null) 'description': description,
      'targetId': targetId,
      if (target != null) 'target': target?.toJson(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScheduledNotifyInstance',
      if (id != null) 'id': id?.toJson(),
      if (description != null) 'description': description,
      'targetId': targetId,
      if (target != null) 'target': target?.toJsonForProtocol(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScheduledNotifyInstanceImpl extends ScheduledNotifyInstance {
  _ScheduledNotifyInstanceImpl({
    _isc.UuidValue? id,
    String? description,
    required int targetId,
    _i2j2xfrn.AppUser? target,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         description: description,
         targetId: targetId,
         target: target,
         scheduledAt: scheduledAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ScheduledNotifyInstance]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScheduledNotifyInstance copyWith({
    Object? id = _Undefined,
    Object? description = _Undefined,
    int? targetId,
    Object? target = _Undefined,
    Object? scheduledAt = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return ScheduledNotifyInstance(
      id: id is _isc.UuidValue? ? id : this.id,
      description: description is String? ? description : this.description,
      targetId: targetId ?? this.targetId,
      target: target is _i2j2xfrn.AppUser? ? target : this.target?.copyWith(),
      scheduledAt: scheduledAt is DateTime? ? scheduledAt : this.scheduledAt,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
