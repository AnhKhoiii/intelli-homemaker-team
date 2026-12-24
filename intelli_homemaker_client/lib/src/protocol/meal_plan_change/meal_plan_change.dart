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
import '../assistant/meal_dish_ref.dart' as _ishxmtsl;

/// Một thay đổi lịch ăn người dùng đã xác nhận. Server ghi mọi bước trong một
/// transaction.
abstract class MealPlanChange
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealPlanChange._({
    required this.familyGroupId,
    required this.entryId,
    this.dish,
    this.newDish,
    this.scheduledAt,
    this.mealType,
  });

  factory MealPlanChange({
    required _isc.UuidValue familyGroupId,
    required _isc.UuidValue entryId,
    _ishxmtsl.MealDishRef? dish,
    _ishxmtsl.MealDishRef? newDish,
    DateTime? scheduledAt,
    String? mealType,
  }) = _MealPlanChangeImpl;

  factory MealPlanChange.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealPlanChange(
      familyGroupId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyGroupId'],
      ),
      entryId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['entryId'],
      ),
      dish: jsonSerialization['dish'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ishxmtsl.MealDishRef>(
              jsonSerialization['dish'],
            ),
      newDish: jsonSerialization['newDish'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ishxmtsl.MealDishRef>(
              jsonSerialization['newDish'],
            ),
      scheduledAt: jsonSerialization['scheduledAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['scheduledAt'],
            ),
      mealType: jsonSerialization['mealType'] as String?,
    );
  }

  _isc.UuidValue familyGroupId;

  _isc.UuidValue entryId;

  /// Món bị chuyển hoặc đổi. Rỗng là cả bữa.
  _ishxmtsl.MealDishRef? dish;

  /// Món thay cho `dish`, hoặc món thêm vào bữa trống.
  _ishxmtsl.MealDishRef? newDish;

  /// Thời điểm mới của bữa. Rỗng là giữ ngày.
  DateTime? scheduledAt;

  /// `breakfast`, `lunch`, `dinner` hoặc `snack`. Rỗng là giữ bữa.
  String? mealType;

  /// Returns a shallow copy of this [MealPlanChange]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealPlanChange copyWith({
    _isc.UuidValue? familyGroupId,
    _isc.UuidValue? entryId,
    _ishxmtsl.MealDishRef? dish,
    _ishxmtsl.MealDishRef? newDish,
    DateTime? scheduledAt,
    String? mealType,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealPlanChange',
      'familyGroupId': familyGroupId.toJson(),
      'entryId': entryId.toJson(),
      if (dish != null) 'dish': dish?.toJson(),
      if (newDish != null) 'newDish': newDish?.toJson(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (mealType != null) 'mealType': mealType,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealPlanChange',
      'familyGroupId': familyGroupId.toJson(),
      'entryId': entryId.toJson(),
      if (dish != null) 'dish': dish?.toJsonForProtocol(),
      if (newDish != null) 'newDish': newDish?.toJsonForProtocol(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (mealType != null) 'mealType': mealType,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealPlanChangeImpl extends MealPlanChange {
  _MealPlanChangeImpl({
    required _isc.UuidValue familyGroupId,
    required _isc.UuidValue entryId,
    _ishxmtsl.MealDishRef? dish,
    _ishxmtsl.MealDishRef? newDish,
    DateTime? scheduledAt,
    String? mealType,
  }) : super._(
         familyGroupId: familyGroupId,
         entryId: entryId,
         dish: dish,
         newDish: newDish,
         scheduledAt: scheduledAt,
         mealType: mealType,
       );

  /// Returns a shallow copy of this [MealPlanChange]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealPlanChange copyWith({
    _isc.UuidValue? familyGroupId,
    _isc.UuidValue? entryId,
    Object? dish = _Undefined,
    Object? newDish = _Undefined,
    Object? scheduledAt = _Undefined,
    Object? mealType = _Undefined,
  }) {
    return MealPlanChange(
      familyGroupId: familyGroupId ?? this.familyGroupId,
      entryId: entryId ?? this.entryId,
      dish: dish is _ishxmtsl.MealDishRef? ? dish : this.dish?.copyWith(),
      newDish: newDish is _ishxmtsl.MealDishRef?
          ? newDish
          : this.newDish?.copyWith(),
      scheduledAt: scheduledAt is DateTime? ? scheduledAt : this.scheduledAt,
      mealType: mealType is String? ? mealType : this.mealType,
    );
  }
}
