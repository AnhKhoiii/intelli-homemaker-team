import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../application/fridge_controller.dart';
import '../../../shared/utils/vietnam_date.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import 'widgets/catalog_food_picker_sheet.dart';
import 'widgets/food_card.dart';
import 'widgets/food_filter_bar.dart';
import 'widgets/fridge_item_card.dart';
import 'widgets/fridge_item_editor_sheet.dart';
import 'widgets/fridge_search_dropbar.dart';

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({
    super.key,
    required this.controller,
    this.onOpenAddSheet,
    this.onOpenEditSheet,
    this.onOpenReminders,
  });

  final FridgeController controller;
  final VoidCallback? onOpenAddSheet;
  final ValueChanged<FridgeItem>? onOpenEditSheet;
  final VoidCallback? onOpenReminders;

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<FridgeItem> _getSortedList(List<FridgeItem> items) {
    final today = widget.controller.today;

    final sorted = List<FridgeItem>.from(items);
    sorted.sort((a, b) {
      int getPriority(FridgeItem item) {
        if (item.expiryDate == null) return 4;
        final diff = daysBetween(today, item.expiryDate!);
        if (diff < 0) return 0; // expired
        if (diff == 0) return 1; // today
        if (diff <= 3) return 2; // soon
        return 3; // later
      }

      final pA = getPriority(a);
      final pB = getPriority(b);
      if (pA != pB) return pA.compareTo(pB);

      if (a.expiryDate != null && b.expiryDate != null) {
        final dateCmp = a.expiryDate!.compareTo(b.expiryDate!);
        if (dateCmp != 0) return dateCmp;
      }

      return a.name.compareTo(b.name);
    });

    return sorted;
  }

  void _openAddFlow() {
    if (widget.onOpenAddSheet != null) {
      widget.onOpenAddSheet!();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return CatalogFoodPickerSheet(
          controller: widget.controller,
          onSelectFood: (FoodCatalogItem food) {
            Navigator.pop(context);
            _openEditorSheet(catalogItem: food);
          },
          onSelectExistingItemForEdit: (FridgeItem existing) {
            Navigator.pop(context);
            _openEditorSheet(itemToEdit: existing);
          },
        );
      },
    );
  }

  void _openEditorSheet({
    FoodCatalogItem? catalogItem,
    FridgeItem? itemToEdit,
  }) {
    if (widget.onOpenEditSheet != null && itemToEdit != null) {
      widget.onOpenEditSheet!(itemToEdit);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return FridgeItemEditorSheet(
          controller: widget.controller,
          catalogItem: catalogItem,
          itemToEdit: itemToEdit,
        );
      },
    );
  }

  void _scrollToItem(FridgeItem item) {
    showFridgeItemDetailSheet(
      context: context,
      item: item,
      onEdit: () {
        _openEditorSheet(itemToEdit: item);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final items = widget.controller.filteredItems;
        final sortedItems = _getSortedList(items);
        final totalCount = widget.controller.items.length;
        final attentionCount = widget.controller.attentionCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tủ lạnh'),
            actions: [
              IconButton(
                icon: Badge(
                  isLabelVisible: attentionCount > 0,
                  label: Text('$attentionCount'),
                  backgroundColor: AppColors.danger,
                  child: const Icon(Icons.notifications_outlined),
                ),
                tooltip: 'Nhắc nhở',
                onPressed: widget.onOpenReminders ?? () {},
              ),
              const SizedBox(width: 8),
              const UserAvatar(
                isCurrentUser: true,
                radius: 18,
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.primary,
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: Column(
            children: [
              // Header section: Inventory count summary & Mode switcher
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalCount loại thực phẩm · $attentionCount sắp hết hạn',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FridgeSearchDropbar(
                      query: widget.controller.searchQuery,
                      onQueryChanged: widget.controller.setSearchQuery,
                      items: widget.controller.items,
                      onItemSelected: _scrollToItem,
                      onAddFromCatalog: _openAddFlow,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: FoodFilterBar(
                  categories: widget.controller.categories,
                  selectedCategory: widget.controller.selectedCategory,
                  onCategorySelected: widget.controller.setCategory,
                  onAddFoodPressed: _openAddFlow,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Nhấn giữ thẻ để xem tùy chọn',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: _buildGridView(sortedItems),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddFlow,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Thêm thực phẩm',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridView(List<FridgeItem> sortedItems) {
    if (widget.controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.controller.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.kitchen_outlined,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Tủ lạnh chưa có thực phẩm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Hãy thêm thực phẩm có sẵn trong danh mục admin để theo dõi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _openAddFlow,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Thêm thực phẩm'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(180, 44),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (sortedItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Không tìm thấy thực phẩm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Không có thực phẩm nào phù hợp với bộ lọc hoặc từ khóa tìm kiếm.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  widget.controller.clearFilters();
                },
                icon: const Icon(Icons.clear_all_rounded),
                label: const Text('Xóa bộ lọc'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(160, 44),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: sortedItems.length,
      itemBuilder: (context, index) {
        final item = sortedItems[index];
        final catalogItem = widget.controller.getCatalogItem(item.foodId);
        return FoodCard(
          today: widget.controller.today,
          item: item,
          catalogItem: catalogItem,
          onTap: () {
            showFridgeItemDetailSheet(
              context: context,
              item: item,
              onEdit: () {
                _openEditorSheet(itemToEdit: item);
              },
            );
          },
          onLongPress: () {
            showFridgeItemDetailSheet(
              context: context,
              item: item,
              onEdit: () {
                _openEditorSheet(itemToEdit: item);
              },
            );
          },
        );
      },
    );
  }
}
