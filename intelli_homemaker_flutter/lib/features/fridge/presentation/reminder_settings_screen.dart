import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../application/fridge_controller.dart';
import '../domain/reminder_preferences.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key, required this.controller});

  final FridgeController controller;

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  late ReminderPreferences _preferences;
  bool _savedFeedback = false;

  @override
  void initState() {
    super.initState();
    _preferences = widget.controller.preferences;
  }

  Future<void> _update(ReminderPreferences newPrefs) async {
    setState(() {
      _preferences = newPrefs;
      _savedFeedback = true;
    });
    await widget.controller.savePreferences(newPrefs);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _savedFeedback = false;
        });
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _preferences.reminderHour,
        minute: _preferences.reminderMinute,
      ),
    );
    if (picked != null) {
      _update(
        _preferences.copyWith(
          reminderHour: picked.hour,
          reminderMinute: picked.minute,
        ),
      );
    }
  }

  String _formatTime() {
    final hour = _preferences.reminderHour.toString().padLeft(2, '0');
    final minute = _preferences.reminderMinute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _buildSummaryText() {
    if (!_preferences.enabled) {
      return 'Nhắc nhở đang tắt. Bạn sẽ không nhận thông báo.';
    }

    final leadParts = <String>[];
    if (_preferences.leadTimesInDays.contains(1)) leadParts.add('1 ngày');
    if (_preferences.leadTimesInDays.contains(3)) leadParts.add('3 ngày');
    if (_preferences.leadTimesInDays.contains(7)) leadParts.add('7 ngày');
    if (_preferences.leadTimesInDays.contains(0)) leadParts.add('ngày hết hạn');

    final leadsStr = leadParts.isEmpty
        ? 'đúng ngày hết hạn'
        : leadParts.join(', ');
    return 'Gửi nhắc lúc ${_formatTime()}, trước hạn $leadsStr.';
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = _preferences.enabled;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt nhắc nhở'),
        actions: [
          if (_savedFeedback)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_rounded, color: AppColors.primary, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Đã lưu',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Master switch card
          Card(
            child: SwitchListTile(
              title: const Text(
                'Bật nhắc nhở',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Nhận thông báo khi thực phẩm sắp hết hạn',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              value: _preferences.enabled,
              activeTrackColor: AppColors.primary,
              onChanged: (val) {
                _update(_preferences.copyWith(enabled: val));
              },
            ),
          ),
          const SizedBox(height: 16),

          // Lead times section
          Opacity(
            opacity: isEnabled ? 1.0 : 0.45,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nhắc trước ngày hết hạn',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Chọn một hoặc nhiều thời điểm nhận nhắc nhở',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildLeadTimeChip(1, '1 ngày', isEnabled),
                        _buildLeadTimeChip(3, '3 ngày', isEnabled),
                        _buildLeadTimeChip(7, '7 ngày', isEnabled),
                        _buildLeadTimeChip(0, 'Ngày hết hạn', isEnabled),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Reminder Time section
          Opacity(
            opacity: isEnabled ? 1.0 : 0.45,
            child: Card(
              child: ListTile(
                title: const Text(
                  'Giờ gửi nhắc',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Thời điểm gửi thông báo mỗi ngày',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                onTap: isEnabled ? _pickTime : null,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Channels section
          Opacity(
            opacity: isEnabled ? 1.0 : 0.45,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kênh nhắc nhở',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Trong ứng dụng (In-app)'),
                      subtitle: const Text(
                        'Luôn hiển thị danh sách trong tab Nhắc nhở',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: true,
                      onChanged: null, // Always enabled
                    ),
                    const Divider(color: AppColors.outline),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Thông báo trên thiết bị'),
                      subtitle: const Text(
                        'Nhận thông báo đẩy hoặc thông báo hệ thống',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _preferences.notificationEnabled,
                      activeTrackColor: AppColors.primary,
                      onChanged: isEnabled
                          ? (val) {
                              _update(
                                _preferences.copyWith(
                                  notificationEnabled: val,
                                ),
                              );
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Summary box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withAlpha(50)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.alarm_on_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _buildSummaryText(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeadTimeChip(int days, String label, bool isEnabled) {
    final isSelected = _preferences.leadTimesInDays.contains(days);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: isEnabled
          ? (selected) {
              final newSet = Set<int>.from(_preferences.leadTimesInDays);
              if (selected) {
                newSet.add(days);
              } else {
                newSet.remove(days);
              }
              _update(_preferences.copyWith(leadTimesInDays: newSet));
            }
          : null,
    );
  }
}
