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
import '../fridge_change/fridge_change_line.dart' as _iaugli6a;

/// Bản xem trước thay đổi tủ, chỉ sống ở app cho tới khi người dùng xác nhận.
abstract class FridgeChangeProposal
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeChangeProposal._({
    required this.familyGroupId,
    required this.lines,
    this.recipeName,
    required this.missingFromFridge,
  });

  factory FridgeChangeProposal({
    required _isc.UuidValue familyGroupId,
    required List<_iaugli6a.FridgeChangeLine> lines,
    String? recipeName,
    required List<String> missingFromFridge,
  }) = _FridgeChangeProposalImpl;

  factory FridgeChangeProposal.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FridgeChangeProposal(
      familyGroupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyGroupId'],
      ),
      lines: _ihwr3b3k.Protocol().deserialize<List<_iaugli6a.FridgeChangeLine>>(
        jsonSerialization['lines'],
      ),
      recipeName: jsonSerialization['recipeName'] as String?,
      missingFromFridge: _ihwr3b3k.Protocol().deserialize<List<String>>(
        jsonSerialization['missingFromFridge'],
      ),
    );
  }

  _isc.UuidValue familyGroupId;

  List<_iaugli6a.FridgeChangeLine> lines;

  String? recipeName;

  /// Nguyên liệu của công thức mà tủ không có.
  List<String> missingFromFridge;

  /// Returns a shallow copy of this [FridgeChangeProposal]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeChangeProposal copyWith({
    _isc.UuidValue? familyGroupId,
    List<_iaugli6a.FridgeChangeLine>? lines,
    String? recipeName,
    List<String>? missingFromFridge,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChangeProposal',
      'familyGroupId': familyGroupId.toJson(),
      'lines': lines.toJson(valueToJson: (v) => v.toJson()),
      if (recipeName != null) 'recipeName': recipeName,
      'missingFromFridge': missingFromFridge.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChangeProposal',
      'familyGroupId': familyGroupId.toJson(),
      'lines': lines.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (recipeName != null) 'recipeName': recipeName,
      'missingFromFridge': missingFromFridge.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeChangeProposalImpl extends FridgeChangeProposal {
  _FridgeChangeProposalImpl({
    required _isc.UuidValue familyGroupId,
    required List<_iaugli6a.FridgeChangeLine> lines,
    String? recipeName,
    required List<String> missingFromFridge,
  }) : super._(
         familyGroupId: familyGroupId,
         lines: lines,
         recipeName: recipeName,
         missingFromFridge: missingFromFridge,
       );

  /// Returns a shallow copy of this [FridgeChangeProposal]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeChangeProposal copyWith({
    _isc.UuidValue? familyGroupId,
    List<_iaugli6a.FridgeChangeLine>? lines,
    Object? recipeName = _Undefined,
    List<String>? missingFromFridge,
  }) {
    return FridgeChangeProposal(
      familyGroupId: familyGroupId ?? this.familyGroupId,
      lines: lines ?? this.lines.map((e0) => e0.copyWith()).toList(),
      recipeName: recipeName is String? ? recipeName : this.recipeName,
      missingFromFridge:
          missingFromFridge ?? this.missingFromFridge.map((e0) => e0).toList(),
    );
  }
}
