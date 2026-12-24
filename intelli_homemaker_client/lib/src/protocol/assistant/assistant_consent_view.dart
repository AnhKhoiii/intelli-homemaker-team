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
import '../assistant/ai_recipient.dart' as _iv66jz3j;

/// Trạng thái đồng ý của người gọi cùng nơi nhận dữ liệu hiện tại.
abstract class AssistantConsentView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantConsentView._({
    required this.granted,
    required this.recipient,
  });

  factory AssistantConsentView({
    required bool granted,
    required _iv66jz3j.AiRecipient recipient,
  }) = _AssistantConsentViewImpl;

  factory AssistantConsentView.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantConsentView(
      granted: _isc.BoolJsonExtension.fromJson(jsonSerialization['granted']),
      recipient: _ihwr3b3k.Protocol().deserialize<_iv66jz3j.AiRecipient>(
        jsonSerialization['recipient'],
      ),
    );
  }

  bool granted;

  _iv66jz3j.AiRecipient recipient;

  /// Returns a shallow copy of this [AssistantConsentView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantConsentView copyWith({
    bool? granted,
    _iv66jz3j.AiRecipient? recipient,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantConsentView',
      'granted': granted,
      'recipient': recipient.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantConsentView',
      'granted': granted,
      'recipient': recipient.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AssistantConsentViewImpl extends AssistantConsentView {
  _AssistantConsentViewImpl({
    required bool granted,
    required _iv66jz3j.AiRecipient recipient,
  }) : super._(
         granted: granted,
         recipient: recipient,
       );

  /// Returns a shallow copy of this [AssistantConsentView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantConsentView copyWith({
    bool? granted,
    _iv66jz3j.AiRecipient? recipient,
  }) {
    return AssistantConsentView(
      granted: granted ?? this.granted,
      recipient: recipient ?? this.recipient.copyWith(),
    );
  }
}
