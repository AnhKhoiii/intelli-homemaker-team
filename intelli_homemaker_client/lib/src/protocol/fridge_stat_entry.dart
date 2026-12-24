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

abstract class FridgeStatEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeStatEntry._({
    required this.timestamp,
    required this.quantityChange,
    required this.unitName,
  });

  factory FridgeStatEntry({
    required DateTime timestamp,
    required double quantityChange,
    required String unitName,
  }) = _FridgeStatEntryImpl;

  factory FridgeStatEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeStatEntry(
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
      quantityChange: (jsonSerialization['quantityChange'] as num).toDouble(),
      unitName: jsonSerialization['unitName'] as String,
    );
  }

  DateTime timestamp;

  double quantityChange;

  String unitName;

  /// Returns a shallow copy of this [FridgeStatEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeStatEntry copyWith({
    DateTime? timestamp,
    double? quantityChange,
    String? unitName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeStatEntry',
      'timestamp': timestamp.toJson(),
      'quantityChange': quantityChange,
      'unitName': unitName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeStatEntry',
      'timestamp': timestamp.toJson(),
      'quantityChange': quantityChange,
      'unitName': unitName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _FridgeStatEntryImpl extends FridgeStatEntry {
  _FridgeStatEntryImpl({
    required DateTime timestamp,
    required double quantityChange,
    required String unitName,
  }) : super._(
         timestamp: timestamp,
         quantityChange: quantityChange,
         unitName: unitName,
       );

  /// Returns a shallow copy of this [FridgeStatEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeStatEntry copyWith({
    DateTime? timestamp,
    double? quantityChange,
    String? unitName,
  }) {
    return FridgeStatEntry(
      timestamp: timestamp ?? this.timestamp,
      quantityChange: quantityChange ?? this.quantityChange,
      unitName: unitName ?? this.unitName,
    );
  }
}
