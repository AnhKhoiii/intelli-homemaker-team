import 'package:flutter/material.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../family/application/family_spaces_controller.dart';
import '../../fridge/application/fridge_controller.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({
    super.key,
    required this.familySpacesController,
    required this.fridgeController,
  });

  final FamilySpacesController familySpacesController;
  final FridgeController fridgeController;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  static const Color _emeraldText = Color(0xFF059669);
  static const Color _emeraldBg = Color(0xFFECFDF5);
  static const Color _roseText = Color(0xFFE11D48);
  static const Color _roseBg = Color(0xFFFFF1F2);

  late int _selectedYear;
  late int _selectedMonth;
  String _selectedCategory = 'Tất cả';
  bool _isLoading = true;
  String? _errorMessage;
  List<protocol.FridgeFoodMonthlyStat> _stats = const [];
  final Set<String> _expandedFoodIds = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    if (widget.fridgeController.catalogFoods.isEmpty) {
      await widget.fridgeController.load();
    }
    await _loadStats();
  }

  Future<void> _loadStats() async {
    final spaceId = widget.familySpacesController.selectedSpaceId;
    if (spaceId == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Vui lòng chọn một không gian gia đình trước.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await app_client.client.fridgeStats.getMonthlyStats(
        protocol.UuidValue.fromString(spaceId),
        year: _selectedYear,
        month: _selectedMonth,
      );
      if (!mounted) return;
      setState(() {
        _stats = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không thể tải dữ liệu thống kê: $e';
        _isLoading = false;
      });
    }
  }

  void _changeMonth(int delta) {
    final next = DateTime(_selectedYear, _selectedMonth + delta, 1);
    setState(() {
      _selectedYear = next.year;
      _selectedMonth = next.month;
      _expandedFoodIds.clear();
    });
    _loadStats();
  }

  String _formatQty(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final categoryByFoodId = <String, String>{
      for (final c in widget.fridgeController.catalogFoods)
        c.id: c.categoryName,
    };

    final filterCategories = <String>{
      'Tất cả',
      ...widget.fridgeController.categories,
      for (final s in _stats)
        categoryByFoodId[s.foodItem.id?.uuid ?? ''] ?? 'Chưa phân loại',
    }.toList();

    final activeCategory = filterCategories.contains(_selectedCategory)
        ? _selectedCategory
        : 'Tất cả';

    final filteredStats = activeCategory == 'Tất cả'
        ? _stats
        : _stats.where((s) {
            final foodCat =
                categoryByFoodId[s.foodItem.id?.uuid ?? ''] ?? 'Chưa phân loại';
            return foodCat == activeCategory;
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê thực phẩm'),
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? _buildErrorState()
                : Column(
                    children: [
                      _buildCategoryChips(filterCategories, activeCategory),
                      Expanded(child: _buildCategoryList(filteredStats)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    final now = DateTime.now();
    final isCurrentOrFuture =
        _selectedYear > now.year ||
        (_selectedYear == now.year && _selectedMonth >= now.month);
    final selectedSpace = widget.familySpacesController.selectedSpace;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
            tooltip: 'Tháng trước',
          ),
          Column(
            children: [
              Text(
                'Tháng ${_selectedMonth.toString().padLeft(2, '0')}/$_selectedYear',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (selectedSpace != null)
                Text(
                  selectedSpace.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          IconButton(
            onPressed: isCurrentOrFuture ? null : () => _changeMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
            tooltip: 'Tháng sau',
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(
    List<String> categories,
    String activeCategory,
  ) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == activeCategory;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) {
              setState(() {
                _selectedCategory = category;
              });
            },
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.primary,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.outline,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            labelStyle: TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          );
        },
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: _loadStats,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(List<protocol.FridgeFoodMonthlyStat> items) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Không có dữ liệu mua sắm hoặc sử dụng trong tháng này.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStats,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => _buildExpandableFoodCard(items[index]),
      ),
    );
  }

  Widget _buildExpandableFoodCard(protocol.FridgeFoodMonthlyStat stat) {
    final foodId = stat.foodItem.id?.uuid ?? stat.foodItem.name;
    final isExpanded = _expandedFoodIds.contains(foodId);

    return Card(
      elevation: AppElevation.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(
          color: isExpanded ? AppColors.primary : AppColors.outline,
          width: isExpanded ? 1.2 : 0.8,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppRadii.md),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedFoodIds.remove(foodId);
                } else {
                  _expandedFoodIds.add(foodId);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.primary,
                    child: const Icon(Icons.restaurant_outlined, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat.foodItem.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            if (stat.totalAdded > 0)
                              _buildDeltaChip(
                                '+${_formatQty(stat.totalAdded)} ${stat.unitName}',
                                _emeraldText,
                                _emeraldBg,
                              ),
                            if (stat.totalConsumed > 0)
                              _buildDeltaChip(
                                '-${_formatQty(stat.totalConsumed)} ${stat.unitName}',
                                _roseText,
                                _roseBg,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Còn ${_formatQty(stat.closingQuantity)} ${stat.unitName}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) _buildDetailTable(stat),
        ],
      ),
    );
  }

  Widget _buildDeltaChip(String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildDetailTable(protocol.FridgeFoodMonthlyStat stat) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.md),
        ),
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Thời gian',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Số lượng đã thêm / đã sử dụng',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.outline),
          for (final entry in stat.entries) ...[
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      _formatDateTime(entry.timestamp),
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: entry.quantityChange >= 0
                              ? _emeraldBg
                              : _roseBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          entry.quantityChange >= 0
                              ? '+${_formatQty(entry.quantityChange)} ${entry.unitName}'
                              : '-${_formatQty(entry.quantityChange.abs())} ${entry.unitName}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: entry.quantityChange >= 0
                                ? _emeraldText
                                : _roseText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.outline),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppRadii.md),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Còn lại sau tháng $_selectedMonth:',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      '${_formatQty(stat.closingQuantity)} ${stat.unitName}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Tháng trước: ${_formatQty(stat.openingQuantity)}  |  '
                  'Thêm: +${_formatQty(stat.totalAdded)}  |  '
                  'Dùng: -${_formatQty(stat.totalConsumed)} (${stat.unitName})',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
