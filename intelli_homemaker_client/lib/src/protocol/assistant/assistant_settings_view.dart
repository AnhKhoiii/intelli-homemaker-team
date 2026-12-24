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

/// Cài đặt trợ lý AI trả về cho ứng dụng.
abstract class AssistantSettingsView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantSettingsView._({required this.allowUnsavedMealPlan});

  factory AssistantSettingsView({required bool allowUnsavedMealPlan}) =
      _AssistantSettingsViewImpl;

  factory AssistantSettingsView.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantSettingsView(
      allowUnsavedMealPlan: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['allowUnsavedMealPlan'],
      ),
    );
  }

  bool allowUnsavedMealPlan;

  /// Returns a shallow copy of this [AssistantSettingsView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantSettingsView copyWith({bool? allowUnsavedMealPlan});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantSettingsView',
      'allowUnsavedMealPlan': allowUnsavedMealPlan,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantSettingsView',
      'allowUnsavedMealPlan': allowUnsavedMealPlan,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AssistantSettingsViewImpl extends AssistantSettingsView {
  _AssistantSettingsViewImpl({required bool allowUnsavedMealPlan})
    : super._(allowUnsavedMealPlan: allowUnsavedMealPlan);

  /// Returns a shallow copy of this [AssistantSettingsView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantSettingsView copyWith({bool? allowUnsavedMealPlan}) {
    return AssistantSettingsView(
      allowUnsavedMealPlan: allowUnsavedMealPlan ?? this.allowUnsavedMealPlan,
    );
  }
}
