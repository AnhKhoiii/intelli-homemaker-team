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
import 'measuring_unit.dart' as _ildps4zx;

abstract class MeasuringUnit
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MeasuringUnit._({
    this.id,
    required this.name,
    required this.baseUnitId,
    this.baseUnit,
    this.scaleFactor,
    this.createdAt,
  });

  factory MeasuringUnit({
    _isc.UuidValue? id,
    required String name,
    required _isc.UuidValue baseUnitId,
    _ildps4zx.MeasuringUnit? baseUnit,
    double? scaleFactor,
    DateTime? createdAt,
  }) = _MeasuringUnitImpl;

  factory MeasuringUnit.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeasuringUnit(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      baseUnitId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['baseUnitId'],
      ),
      baseUnit: jsonSerialization['baseUnit'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ildps4zx.MeasuringUnit>(
              jsonSerialization['baseUnit'],
            ),
      scaleFactor: (jsonSerialization['scaleFactor'] as num?)?.toDouble(),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  String name;

  _isc.UuidValue baseUnitId;

  _ildps4zx.MeasuringUnit? baseUnit;

  double? scaleFactor;

  DateTime? createdAt;

  /// Returns a shallow copy of this [MeasuringUnit]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MeasuringUnit copyWith({
    _isc.UuidValue? id,
    String? name,
    _isc.UuidValue? baseUnitId,
    _ildps4zx.MeasuringUnit? baseUnit,
    double? scaleFactor,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeasuringUnit',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'baseUnitId': baseUnitId.toJson(),
      if (baseUnit != null) 'baseUnit': baseUnit?.toJson(),
      if (scaleFactor != null) 'scaleFactor': scaleFactor,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeasuringUnit',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'baseUnitId': baseUnitId.toJson(),
      if (baseUnit != null) 'baseUnit': baseUnit?.toJsonForProtocol(),
      if (scaleFactor != null) 'scaleFactor': scaleFactor,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MeasuringUnitImpl extends MeasuringUnit {
  _MeasuringUnitImpl({
    _isc.UuidValue? id,
    required String name,
    required _isc.UuidValue baseUnitId,
    _ildps4zx.MeasuringUnit? baseUnit,
    double? scaleFactor,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         baseUnitId: baseUnitId,
         baseUnit: baseUnit,
         scaleFactor: scaleFactor,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MeasuringUnit]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MeasuringUnit copyWith({
    Object? id = _Undefined,
    String? name,
    _isc.UuidValue? baseUnitId,
    Object? baseUnit = _Undefined,
    Object? scaleFactor = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return MeasuringUnit(
      id: id is _isc.UuidValue? ? id : this.id,
      name: name ?? this.name,
      baseUnitId: baseUnitId ?? this.baseUnitId,
      baseUnit: baseUnit is _ildps4zx.MeasuringUnit?
          ? baseUnit
          : this.baseUnit?.copyWith(),
      scaleFactor: scaleFactor is double? ? scaleFactor : this.scaleFactor,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
