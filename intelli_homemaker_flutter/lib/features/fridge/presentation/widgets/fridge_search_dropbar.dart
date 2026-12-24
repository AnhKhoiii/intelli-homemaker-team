import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/fridge_item.dart';
import 'food_icon.dart';

class FridgeSearchDropbar extends StatefulWidget {
  const FridgeSearchDropbar({
    super.key,
    required this.query,
    required this.onQueryChanged,
    required this.items,
    required this.onItemSelected,
    required this.onAddFromCatalog,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final List<FridgeItem> items;
  final ValueChanged<FridgeItem> onItemSelected;
  final VoidCallback onAddFromCatalog;

  @override
  State<FridgeSearchDropbar> createState() => _FridgeSearchDropbarState();
}

class _FridgeSearchDropbarState extends State<FridgeSearchDropbar> {
  bool _isExpanded = false;
  late final TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant FridgeSearchDropbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _textController.text) {
      _textController.text = widget.query;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _expand() {
    setState(() {
      _isExpanded = true;
    });
    _focusNode.requestFocus();
  }

  void _collapse() {
    setState(() {
      _isExpanded = false;
    });
    _focusNode.unfocus();
  }

  void _clear() {
    _textController.clear();
    widget.onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? widget.items
        : widget.items
              .where(
                (item) =>
                    item.name.toLowerCase().contains(query) ||
                    item.note.toLowerCase().contains(query),
              )
              .toList();

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search bar header
          GestureDetector(
            onTap: _isExpanded ? null : _expand,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isExpanded ? AppColors.primary : AppColors.outline,
                  width: _isExpanded ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(8),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _isExpanded
                        ? TextField(
                            controller: _textController,
                            focusNode: _focusNode,
                            decoration: const InputDecoration(
                              hintText: 'Tìm trong tủ lạnh',
                              hintStyle: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              filled: false,
                            ),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            onChanged: widget.onQueryChanged,
                          )
                        : Text(
                            widget.query.isEmpty
                                ? 'Tìm trong tủ lạnh'
                                : widget.query,
                            style: TextStyle(
                              color: widget.query.isEmpty
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: widget.query.isEmpty
                                  ? FontWeight.w400
                                  : FontWeight.w500,
                            ),
                          ),
                  ),
                  if (widget.query.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      color: AppColors.textSecondary,
                      onPressed: _clear,
                    ),
                  IconButton(
                    icon: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 22,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    color: AppColors.textSecondary,
                    onPressed: _isExpanded ? _collapse : _expand,
                  ),
                ],
              ),
            ),
          ),
          // Expanded dropdown results panel
          if (_isExpanded) ...[
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.40,
              ),
              child: Material(
                color: AppColors.surface,
                elevation: 4,
                shadowColor: Colors.black.withAlpha(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.outline),
                ),
                clipBehavior: Clip.antiAlias,
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Không tìm thấy trong tủ lạnh',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Bạn có muốn thêm món này từ danh mục không?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () {
                                _collapse();
                                widget.onAddFromCatalog();
                              },
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Thêm từ danh mục'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(40),
                              ),
                            ),
                          ],
                        ),
                      )
                    : SizedBox(
                        height: (filtered.length * 56.0).clamp(56.0, 240.0),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: AppColors.outline,
                            indent: 56,
                          ),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return Material(
                              color: Colors.transparent,
                              child: ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 2,
                                ),
                                leading: FoodIcon(
                                  iconKey: item.iconKey,
                                  size: 20,
                                  containerSize: 36,
                                ),
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  item.quantity != null
                                      ? '${item.quantity!.toStringAsFixed(item.quantity! % 1 == 0 ? 0 : 1)} ${item.unitName ?? ''}'
                                      : (item.note.isNotEmpty
                                            ? item.note
                                            : 'Đang lưu trữ'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                                onTap: () {
                                  _collapse();
                                  widget.onItemSelected(item);
                                },
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
