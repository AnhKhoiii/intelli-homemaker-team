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
import 'package:intelli_homemaker_server/src/generated/protocol.dart'
    as _i6dd99fd;
import 'package:serverpod/serverpod.dart' as _is;

/// Chỉ để Serverpod 4.0.2 sinh phần giải mã `List<int>` cho
/// `FridgeChangeException.lineIndexes`: bản này bỏ qua kiểu chỉ xuất hiện trong
/// model `exception:`, nên app không đọc được lỗi. Không code nào dùng lớp này.
/// Xóa được khi nâng Serverpod lên 4.1.
abstract class FridgeChangeLineIndexes
    implements _is.SerializableModel, _is.ProtocolSerialization {
  FridgeChangeLineIndexes._({required this.lineIndexes});

  factory FridgeChangeLineIndexes({required List<int> lineIndexes}) =
      _FridgeChangeLineIndexesImpl;

  factory FridgeChangeLineIndexes.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FridgeChangeLineIndexes(
      lineIndexes: _i6dd99fd.Protocol().deserialize<List<int>>(
        jsonSerialization['lineIndexes'],
      ),
    );
  }

  List<int> lineIndexes;

  /// Returns a shallow copy of this [FridgeChangeLineIndexes]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FridgeChangeLineIndexes copyWith({List<int>? lineIndexes});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChangeLineIndexes',
      'lineIndexes': lineIndexes.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChangeLineIndexes',
      'lineIndexes': lineIndexes.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _FridgeChangeLineIndexesImpl extends FridgeChangeLineIndexes {
  _FridgeChangeLineIndexesImpl({required List<int> lineIndexes})
    : super._(lineIndexes: lineIndexes);

  /// Returns a shallow copy of this [FridgeChangeLineIndexes]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FridgeChangeLineIndexes copyWith({List<int>? lineIndexes}) {
    return FridgeChangeLineIndexes(
      lineIndexes: lineIndexes ?? this.lineIndexes.map((e0) => e0).toList(),
    );
  }
}
