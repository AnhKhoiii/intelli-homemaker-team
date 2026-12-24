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

abstract class FamilyGroup
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FamilyGroup._({
    this.id,
    this.name,
    required this.createById,
    this.createBy,
    this.createdAt,
  });

  factory FamilyGroup({
    _isc.UuidValue? id,
    String? name,
    required int createById,
    _i2j2xfrn.AppUser? createBy,
    DateTime? createdAt,
  }) = _FamilyGroupImpl;

  factory FamilyGroup.fromJson(Map<String, dynamic> jsonSerialization) {
    return FamilyGroup(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String?,
      createById: jsonSerialization['createById'] as int,
      createBy: jsonSerialization['createBy'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['createBy'],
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

  String? name;

  int createById;

  _i2j2xfrn.AppUser? createBy;

  DateTime? createdAt;

  /// Returns a shallow copy of this [FamilyGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FamilyGroup copyWith({
    _isc.UuidValue? id,
    String? name,
    int? createById,
    _i2j2xfrn.AppUser? createBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FamilyGroup',
      if (id != null) 'id': id?.toJson(),
      if (name != null) 'name': name,
      'createById': createById,
      if (createBy != null) 'createBy': createBy?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FamilyGroup',
      if (id != null) 'id': id?.toJson(),
      if (name != null) 'name': name,
      'createById': createById,
      if (createBy != null) 'createBy': createBy?.toJsonForProtocol(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FamilyGroupImpl extends FamilyGroup {
  _FamilyGroupImpl({
    _isc.UuidValue? id,
    String? name,
    required int createById,
    _i2j2xfrn.AppUser? createBy,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         createById: createById,
         createBy: createBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FamilyGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FamilyGroup copyWith({
    Object? id = _Undefined,
    Object? name = _Undefined,
    int? createById,
    Object? createBy = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return FamilyGroup(
      id: id is _isc.UuidValue? ? id : this.id,
      name: name is String? ? name : this.name,
      createById: createById ?? this.createById,
      createBy: createBy is _i2j2xfrn.AppUser?
          ? createBy
          : this.createBy?.copyWith(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
