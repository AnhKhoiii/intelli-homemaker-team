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

abstract class FoodItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FoodItem._({
    this.id,
    required this.name,
    this.description,
    this.createdAt,
  });

  factory FoodItem({
    _isc.UuidValue? id,
    required String name,
    String? description,
    DateTime? createdAt,
  }) = _FoodItemImpl;

  factory FoodItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return FoodItem(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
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

  String? description;

  DateTime? createdAt;

  /// Returns a shallow copy of this [FoodItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FoodItem copyWith({
    _isc.UuidValue? id,
    String? name,
    String? description,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FoodItem',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FoodItem',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FoodItemImpl extends FoodItem {
  _FoodItemImpl({
    _isc.UuidValue? id,
    required String name,
    String? description,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         description: description,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FoodItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FoodItem copyWith({
    Object? id = _Undefined,
    String? name,
    Object? description = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return FoodItem(
      id: id is _isc.UuidValue? ? id : this.id,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}
