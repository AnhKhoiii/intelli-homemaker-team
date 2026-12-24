import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../application/fridge_controller.dart';
import '../../../shared/utils/vietnam_date.dart';
import '../domain/fridge_item.dart';
import 'reminder_settings_screen.dart';
import 'widgets/fridge_item_card.dart';
import 'widgets/fridge_item_editor_sheet.dart';
import 'widgets/reminder_card.dart';

enum ReminderFilter { all, soon, today, expired }

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({
    super.key,
    required this.controller,
    this.onNavigateToFridge,
  });

  final FridgeController controller;
  final VoidCallback? onNavigateToFridge;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  ReminderFilter _selectedFilter = ReminderFilter.all;

  String _formatDateShort(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  void _openEditSheet(FridgeItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return FridgeItemEditorSheet(
          controller: widget.controller,
          itemToEdit: item,
        );
      },
    );
  }

  void _viewInFridge(FridgeItem item) {
    showFridgeItemDetailSheet(
      context: context,
      item: item,
      onEdit: () => _openEditSheet(item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final today = widget.controller.today;

        // Only items that have expiry dates
        final expiryItems = widget.controller.items
            .where((item) => item.expiryDate != null)
            .toList();

        // Categorize
        final expiredItems = <FridgeItem>[];
        final todayItems = <FridgeItem>[];
        final soonItems = <FridgeItem>[];

        for (final item in expiryItems) {
          final diff = daysBetween(today, item.expiryDate!);
          if (diff < 0) {
            expiredItems.add(item);
          } else if (diff == 0) {
            todayItems.add(item);
          } else if (diff <= 3) {
            soonItems.add(item);
          }
        }

        // Sort each category ascending by date
        expiredItems.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
        todayItems.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
        soonItems.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

        // Filter based on selected chip
        final showExpired =
            _selectedFilter == ReminderFilter.all ||
            _selectedFilter == ReminderFilter.expired;
        final showToday =
            _selectedFilter == ReminderFilter.all ||
            _selectedFilter == ReminderFilter.today;
        final showSoon =
            _selectedFilter == ReminderFilter.all ||
            _selectedFilter == ReminderFilter.soon;

        final hasAny =
            (showExpired && expiredItems.isNotEmpty) ||
            (showToday && todayItems.isNotEmpty) ||
            (showSoon && soonItems.isNotEmpty);

        final prefs = widget.controller.preferences;
        final summaryString = !prefs.enabled
            ? 'Đang tắt thông báo'
            : prefs.leadTimesInDays.contains(3)
            ? 'Đang nhắc trước 3 ngày'
            : 'Đang nhắc theo cài đặt';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Nhắc nhở'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Cài đặt nhắc nhở',
                onPressed: () {
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReminderSettingsScreen(
                        controller: widget.controller,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lead-time summary header & filter chips
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summaryString,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Tất cả'),
                            selected: _selectedFilter == ReminderFilter.all,
                            onSelected: (sel) {
                              if (sel) {
                                setState(() {
                                  _selectedFilter = ReminderFilter.all;
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text('Sắp hết hạn (${soonItems.length})'),
                            selected: _selectedFilter == ReminderFilter.soon,
                            onSelected: (sel) {
                              if (sel) {
                                setState(() {
                                  _selectedFilter = ReminderFilter.soon;
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text('Hôm nay (${todayItems.length})'),
                            selected: _selectedFilter == ReminderFilter.today,
                            onSelected: (sel) {
                              if (sel) {
                                setState(() {
                                  _selectedFilter = ReminderFilter.today;
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text('Đã hết hạn (${expiredItems.length})'),
                            selected: _selectedFilter == ReminderFilter.expired,
                            onSelected: (sel) {
                              if (sel) {
                                setState(() {
                                  _selectedFilter = ReminderFilter.expired;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Content list or empty state
              Expanded(
                child: !hasAny
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.notifications_off_outlined,
                                size: 56,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Không có nhắc nhở',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tất cả thực phẩm trong bộ lọc này đều an toàn.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (widget.onNavigateToFridge != null)
                                ElevatedButton.icon(
                                  onPressed: widget.onNavigateToFridge,
                                  icon: const Icon(Icons.kitchen_rounded),
                                  label: const Text('Về tủ lạnh'),
                                ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        children: [
                          if (showToday && todayItems.isNotEmpty) ...[
                            _buildSectionHeader(
                              'HÔM NAY · ${_formatDateShort(today)}',
                              AppColors.warning,
                            ),
                            const SizedBox(height: 8),
                            ...todayItems.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ReminderCard(
                                  item: item,
                                  today: today,
                                  onViewInFridge: () => _viewInFridge(item),
                                  onEditExpiry: () => _openEditSheet(item),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (showSoon && soonItems.isNotEmpty) ...[
                            _buildSectionHeader(
                              'SẮP HẾT HẠN',
                              AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            ...soonItems.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ReminderCard(
                                  item: item,
                                  today: today,
                                  onViewInFridge: () => _viewInFridge(item),
                                  onEditExpiry: () => _openEditSheet(item),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (showExpired && expiredItems.isNotEmpty) ...[
                            _buildSectionHeader(
                              'ĐÃ HẾT HẠN',
                              AppColors.danger,
                            ),
                            const SizedBox(height: 8),
                            ...expiredItems.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ReminderCard(
                                  item: item,
                                  today: today,
                                  onViewInFridge: () => _viewInFridge(item),
                                  onEditExpiry: () => _openEditSheet(item),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: color,
          ),
        ),
      ],
    );
  }
}
