import 'package:flutter/material.dart';

import '../../../../shared/theme/app_tokens.dart';

/// Chọn một ngày: "Hôm nay", "Ngày mai" hoặc một ngày khác trong
/// [maxDaysAhead] ngày tới.
class DayChoiceChips extends StatelessWidget {
  const DayChoiceChips({
    super.key,
    required this.today,
    required this.selected,
    required this.onChanged,
    this.maxDaysAhead = 60,
  });

  /// Nửa đêm hôm nay theo giờ máy.
  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onChanged;
  final int maxDaysAhead;

  DateTime get _tomorrow => today.add(const Duration(days: 1));

  bool get _isOtherDay => selected != today && selected != _tomorrow;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: today,
      lastDate: today.add(Duration(days: maxDaysAhead)),
    );
    if (picked != null) {
      onChanged(DateTime(picked.year, picked.month, picked.day));
    }
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        ChoiceChip(
          label: const Text('Hôm nay'),
          selected: selected == today,
          onSelected: (_) => onChanged(today),
        ),
        ChoiceChip(
          label: const Text('Ngày mai'),
          selected: selected == _tomorrow,
          onSelected: (_) => onChanged(_tomorrow),
        ),
        ChoiceChip(
          avatar: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(_isOtherDay ? _formatDate(selected) : 'Chọn ngày khác'),
          selected: _isOtherDay,
          onSelected: (_) => _pickDate(context),
        ),
      ],
    );
  }
}

/// "hôm nay", "ngày mai" hoặc "ngày dd/MM", so với [now].
String dayPhrase(DateTime date, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'hôm nay';
  if (diff == 1) return 'ngày mai';
  return 'ngày ${day.day.toString().padLeft(2, '0')}/'
      '${day.month.toString().padLeft(2, '0')}';
}
