import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/utils/expiry_date_picker.dart';
import '../../../../shared/utils/vietnam_date.dart';
import '../../../../shared/widgets/vietnam_date_hint.dart';
import '../../domain/fridge_proposal.dart';

/// Tối đa 2 chữ số thập phân, dấu phẩy kiểu Việt Nam.
String formatFridgeNumber(double value) => value
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'\.?0+$'), '')
    .replaceAll('.', ',');

/// Ngày theo giờ Việt Nam (UTC+7).
String formatFridgeDate(DateTime time) =>
    formatVietnamDate(vietnamCalendarDate(time));

/// Các ô sửa của một dòng: món (khi chưa khớp), số lượng, đơn vị, hạn dùng.
class FridgeLineEditor extends StatelessWidget {
  const FridgeLineEditor({
    super.key,
    required this.line,
    required this.units,
    required this.onEdit,
    this.searchFoods,
  });

  final FridgeProposalLine line;
  final FridgeUnits units;
  final void Function(VoidCallback change) onEdit;
  final Future<List<FridgeFood>> Function(String query)? searchFoods;

  /// Số đầy đủ để sửa, không làm tròn.
  static String _initialQuantity(double? value) {
    if (value == null) return '';
    final text = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
    return text.replaceAll('.', ',');
  }

  void _setQuantity(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    onEdit(
      () => line.quantity = value != null && value.isFinite && value > 0
          ? value
          : null,
    );
  }

  /// Lưu 00:00 giờ Việt Nam của ngày đã chọn, như server làm với ngày AI đọc.
  Future<void> _pickExpiry(BuildContext context) async {
    final current = line.expiry;
    final picked = await pickExpiryDate(
      context,
      selected: current == null ? null : vietnamCalendarDate(current),
      today: vietnamToday(),
    );
    if (picked == null) return;
    onEdit(() => line.expiry = vietnamStartOfDay(picked));
  }

  @override
  Widget build(BuildContext context) {
    if (line.kind == FridgeLineKind.delete) return const SizedBox.shrink();
    final search = searchFoods;
    final choices = units.byId.entries.where((e) => e.value.name.isNotEmpty);
    final sorted = choices.toList()
      ..sort((a, b) => a.value.name.compareTo(b.value.name));
    final expiry = line.expiry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (line.foodItemId == null && search != null)
          _FoodSearch(
            search: search,
            onPicked: (food) => onEdit(
              () => line
                ..foodItemId = food.id
                ..name = food.name,
            ),
          ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          children: [
            SizedBox(
              width: 96,
              child: TextFormField(
                initialValue: _initialQuantity(line.quantity),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Số lượng',
                  isDense: true,
                ),
                onChanged: _setQuantity,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: DropdownButton<String>(
                isExpanded: true,
                hint: const Text('Đơn vị'),
                value: sorted.any((e) => e.key == line.unitId)
                    ? line.unitId
                    : null,
                items: [
                  for (final entry in sorted)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value.name),
                    ),
                ],
                onChanged: (id) {
                  if (id == null) return;
                  onEdit(
                    () => line
                      ..unitId = id
                      ..unitName = units.byId[id]!.name,
                  );
                },
              ),
            ),
          ],
        ),
        if (line.kind == FridgeLineKind.add ||
            line.kind == FridgeLineKind.update) ...[
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => _pickExpiry(context),
                icon: const Icon(Icons.event_outlined),
                label: Text(expiry == null ? 'Chọn hạn dùng' : 'Đổi hạn dùng'),
              ),
              if (expiry != null)
                TextButton(
                  onPressed: () => onEdit(() => line.expiry = null),
                  child: const Text('Xóa hạn'),
                ),
            ],
          ),
          const VietnamDateHint(),
        ],
      ],
    );
  }
}

/// Ô tìm món trong danh mục, kết quả hiện ngay bên dưới.
class _FoodSearch extends StatefulWidget {
  const _FoodSearch({required this.search, required this.onPicked});

  final Future<List<FridgeFood>> Function(String query) search;
  final ValueChanged<FridgeFood> onPicked;

  @override
  State<_FoodSearch> createState() => _FoodSearchState();
}

class _FoodSearchState extends State<_FoodSearch> {
  /// Server từ chối từ khóa dài hơn mức này.
  static const int _maxQueryLength = 100;

  List<FridgeFood> _results = const [];
  String? _note;

  /// Bỏ kết quả của từ khóa cũ về muộn.
  int _seq = 0;

  Future<void> _search(String text) async {
    final seq = ++_seq;
    final query = text.trim();
    var results = const <FridgeFood>[];
    String? note;
    if (query.isNotEmpty) {
      try {
        results = await widget.search(query);
        if (results.isEmpty) note = 'Không tìm thấy món nào';
      } catch (_) {
        note = 'Chưa tìm được. Bạn thử lại nhé';
      }
    }
    if (!mounted || seq != _seq) return;
    setState(() {
      _results = results;
      _note = note;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: 'Tìm món trong danh mục',
            prefixIcon: Icon(Icons.search),
            isDense: true,
          ),
          inputFormatters: [
            LengthLimitingTextInputFormatter(_maxQueryLength),
          ],
          onChanged: (text) => unawaited(_search(text)),
        ),
        for (final food in _results)
          TextButton(
            onPressed: () => widget.onPicked(food),
            child: Text(food.name),
          ),
        if (_note case final note?)
          Text(note, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}
