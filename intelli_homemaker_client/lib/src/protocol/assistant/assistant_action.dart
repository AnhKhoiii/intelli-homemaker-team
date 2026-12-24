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
import '../assistant/assistant_action_type.dart' as _i14p7tmr;
import '../assistant/meal_dish_ref.dart' as _ishxmtsl;
import '../assistant/meal_suggestion.dart' as _iz84llzm;
import '../assistant/recipe_draft_proposal.dart' as _i29lgtwi;

/// Một việc trợ lý đề xuất làm thay người dùng. Server đã kiểm tra, nhưng
/// chỉ được thực hiện khi người dùng bấm xác nhận trong app.
abstract class AssistantAction
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantAction._({
    required this.type,
    required this.meal,
    required this.date,
    this.mealType,
    this.targetId,
    this.targetLabel,
    this.title,
    this.description,
    this.isCompleted,
    this.isUnsavedMeal,
    this.recipeDraft,
    this.targetDish,
    this.newDish,
    this.keptDishes,
  });

  factory AssistantAction({
    required _i14p7tmr.AssistantActionType type,
    required _iz84llzm.MealSuggestion meal,
    required String date,
    String? mealType,
    _isc.UuidValue? targetId,
    String? targetLabel,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isUnsavedMeal,
    _i29lgtwi.RecipeDraftProposal? recipeDraft,
    _ishxmtsl.MealDishRef? targetDish,
    _ishxmtsl.MealDishRef? newDish,
    List<String>? keptDishes,
  }) = _AssistantActionImpl;

  factory AssistantAction.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantAction(
      type: _i14p7tmr.AssistantActionType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      meal: _ihwr3b3k.Protocol().deserialize<_iz84llzm.MealSuggestion>(
        jsonSerialization['meal'],
      ),
      date: jsonSerialization['date'] as String,
      mealType: jsonSerialization['mealType'] as String?,
      targetId: jsonSerialization['targetId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['targetId']),
      targetLabel: jsonSerialization['targetLabel'] as String?,
      title: jsonSerialization['title'] as String?,
      description: jsonSerialization['description'] as String?,
      isCompleted: jsonSerialization['isCompleted'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isCompleted']),
      isUnsavedMeal: jsonSerialization['isUnsavedMeal'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isUnsavedMeal']),
      recipeDraft: jsonSerialization['recipeDraft'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i29lgtwi.RecipeDraftProposal>(
              jsonSerialization['recipeDraft'],
            ),
      targetDish: jsonSerialization['targetDish'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ishxmtsl.MealDishRef>(
              jsonSerialization['targetDish'],
            ),
      newDish: jsonSerialization['newDish'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ishxmtsl.MealDishRef>(
              jsonSerialization['newDish'],
            ),
      keptDishes: jsonSerialization['keptDishes'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<List<String>>(
              jsonSerialization['keptDishes'],
            ),
    );
  }

  _i14p7tmr.AssistantActionType type;

  /// Món của đề xuất. `recipeId` chỉ lấy từ công thức ứng viên của server.
  _iz84llzm.MealSuggestion meal;

  /// Ngày theo lịch Việt Nam, dạng `yyyy-MM-dd`: ngày bữa ăn, hoặc hạn công việc (có thể rỗng).
  String date;

  /// `breakfast`, `lunch`, `dinner` hoặc `snack` với lịch ăn; `null` với công việc.
  String? mealType;

  _isc.UuidValue? targetId;

  String? targetLabel;

  String? title;

  String? description;

  bool? isCompleted;

  bool? isUnsavedMeal;

  _i29lgtwi.RecipeDraftProposal? recipeDraft;

  /// Món bị chuyển, đổi hoặc bỏ (từ `targetRef`). Rỗng là cả bữa.
  _ishxmtsl.MealDishRef? targetDish;

  /// Món mới thay cho `targetDish`, hoặc món thêm vào bữa trống.
  _ishxmtsl.MealDishRef? newDish;

  /// Tên các món giữ nguyên trong bữa, để thẻ nêu rõ.
  List<String>? keptDishes;

  /// Returns a shallow copy of this [AssistantAction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantAction copyWith({
    _i14p7tmr.AssistantActionType? type,
    _iz84llzm.MealSuggestion? meal,
    String? date,
    String? mealType,
    _isc.UuidValue? targetId,
    String? targetLabel,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isUnsavedMeal,
    _i29lgtwi.RecipeDraftProposal? recipeDraft,
    _ishxmtsl.MealDishRef? targetDish,
    _ishxmtsl.MealDishRef? newDish,
    List<String>? keptDishes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantAction',
      'type': type.toJson(),
      'meal': meal.toJson(),
      'date': date,
      if (mealType != null) 'mealType': mealType,
      if (targetId != null) 'targetId': targetId?.toJson(),
      if (targetLabel != null) 'targetLabel': targetLabel,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (isCompleted != null) 'isCompleted': isCompleted,
      if (isUnsavedMeal != null) 'isUnsavedMeal': isUnsavedMeal,
      if (recipeDraft != null) 'recipeDraft': recipeDraft?.toJson(),
      if (targetDish != null) 'targetDish': targetDish?.toJson(),
      if (newDish != null) 'newDish': newDish?.toJson(),
      if (keptDishes != null) 'keptDishes': keptDishes?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantAction',
      'type': type.toJson(),
      'meal': meal.toJsonForProtocol(),
      'date': date,
      if (mealType != null) 'mealType': mealType,
      if (targetId != null) 'targetId': targetId?.toJson(),
      if (targetLabel != null) 'targetLabel': targetLabel,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (isCompleted != null) 'isCompleted': isCompleted,
      if (isUnsavedMeal != null) 'isUnsavedMeal': isUnsavedMeal,
      if (recipeDraft != null) 'recipeDraft': recipeDraft?.toJsonForProtocol(),
      if (targetDish != null) 'targetDish': targetDish?.toJsonForProtocol(),
      if (newDish != null) 'newDish': newDish?.toJsonForProtocol(),
      if (keptDishes != null) 'keptDishes': keptDishes?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantActionImpl extends AssistantAction {
  _AssistantActionImpl({
    required _i14p7tmr.AssistantActionType type,
    required _iz84llzm.MealSuggestion meal,
    required String date,
    String? mealType,
    _isc.UuidValue? targetId,
    String? targetLabel,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isUnsavedMeal,
    _i29lgtwi.RecipeDraftProposal? recipeDraft,
    _ishxmtsl.MealDishRef? targetDish,
    _ishxmtsl.MealDishRef? newDish,
    List<String>? keptDishes,
  }) : super._(
         type: type,
         meal: meal,
         date: date,
         mealType: mealType,
         targetId: targetId,
         targetLabel: targetLabel,
         title: title,
         description: description,
         isCompleted: isCompleted,
         isUnsavedMeal: isUnsavedMeal,
         recipeDraft: recipeDraft,
         targetDish: targetDish,
         newDish: newDish,
         keptDishes: keptDishes,
       );

  /// Returns a shallow copy of this [AssistantAction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantAction copyWith({
    _i14p7tmr.AssistantActionType? type,
    _iz84llzm.MealSuggestion? meal,
    String? date,
    Object? mealType = _Undefined,
    Object? targetId = _Undefined,
    Object? targetLabel = _Undefined,
    Object? title = _Undefined,
    Object? description = _Undefined,
    Object? isCompleted = _Undefined,
    Object? isUnsavedMeal = _Undefined,
    Object? recipeDraft = _Undefined,
    Object? targetDish = _Undefined,
    Object? newDish = _Undefined,
    Object? keptDishes = _Undefined,
  }) {
    return AssistantAction(
      type: type ?? this.type,
      meal: meal ?? this.meal.copyWith(),
      date: date ?? this.date,
      mealType: mealType is String? ? mealType : this.mealType,
      targetId: targetId is _isc.UuidValue? ? targetId : this.targetId,
      targetLabel: targetLabel is String? ? targetLabel : this.targetLabel,
      title: title is String? ? title : this.title,
      description: description is String? ? description : this.description,
      isCompleted: isCompleted is bool? ? isCompleted : this.isCompleted,
      isUnsavedMeal: isUnsavedMeal is bool?
          ? isUnsavedMeal
          : this.isUnsavedMeal,
      recipeDraft: recipeDraft is _i29lgtwi.RecipeDraftProposal?
          ? recipeDraft
          : this.recipeDraft?.copyWith(),
      targetDish: targetDish is _ishxmtsl.MealDishRef?
          ? targetDish
          : this.targetDish?.copyWith(),
      newDish: newDish is _ishxmtsl.MealDishRef?
          ? newDish
          : this.newDish?.copyWith(),
      keptDishes: keptDishes is List<String>?
          ? keptDishes
          : this.keptDishes?.map((e0) => e0).toList(),
    );
  }
}
