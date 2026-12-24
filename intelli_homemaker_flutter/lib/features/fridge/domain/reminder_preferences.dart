import 'package:flutter/foundation.dart';

@immutable
class ReminderPreferences {
  const ReminderPreferences({
    this.enabled = true,
    this.leadTimesInDays = const {0, 3},
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.notificationEnabled = true,
  });

  final bool enabled;
  final Set<int> leadTimesInDays; // 0 = day of expiry, 1 = 1 day before, 3, 7
  final int reminderHour;
  final int reminderMinute;
  final bool notificationEnabled;

  ReminderPreferences copyWith({
    bool? enabled,
    Set<int>? leadTimesInDays,
    int? reminderHour,
    int? reminderMinute,
    bool? notificationEnabled,
  }) {
    return ReminderPreferences(
      enabled: enabled ?? this.enabled,
      leadTimesInDays: leadTimesInDays ?? this.leadTimesInDays,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderPreferences &&
          runtimeType == other.runtimeType &&
          enabled == other.enabled &&
          setEquals(leadTimesInDays, other.leadTimesInDays) &&
          reminderHour == other.reminderHour &&
          reminderMinute == other.reminderMinute &&
          notificationEnabled == other.notificationEnabled;

  @override
  int get hashCode => Object.hash(
    enabled,
    Object.hashAll(leadTimesInDays),
    reminderHour,
    reminderMinute,
    notificationEnabled,
  );
}
