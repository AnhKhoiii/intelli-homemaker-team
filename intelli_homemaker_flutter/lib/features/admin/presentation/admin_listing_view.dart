import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../application/admin_list_controller.dart';
import '../domain/admin_item.dart';
import '../domain/admin_section.dart';
import 'admin_feedback.dart';
import 'admin_section_info.dart';

/// Danh sách có tìm kiếm, lọc theo trạng thái, thêm, sửa và xóa. Dùng chung
/// cho mọi mảng; từng mảng chỉ khác nhau ở form và nguồn ảnh.
class AdminListingView extends StatefulWidget {
  const AdminListingView({
    super.key,
    required this.section,
    required this.controller,
    required this.onAdd,
    required this.onEdit,
    this.thumbnailLoader,
  });

  final AdminSection section;
  final AdminListController controller;
  final Future<void> Function() onAdd;
  final Future<void> Function(AdminItem item) onEdit;

  /// Ảnh để hiện ở đầu dòng, hoặc `null` nếu mảng này không có ảnh.
  final Future<Uint8List?> Function(AdminItem item)? thumbnailLoader;

  @override
  State<AdminListingView> createState() => _AdminListingViewState();
}

class _AdminListingViewState extends State<AdminListingView> {
  final _search = TextEditingController();
  String _filter = 'Tất cả';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(AdminItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa mục này?'),
        content: Text('“${item.name}” sẽ bị xóa khỏi danh sách.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.controller.remove(item);
    if (mounted) showAdminSuccess(context, widget.controller, 'Đã xóa.');
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final singular = section.singular;
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final items = widget.controller
            .search(_search.text)
            .where(
              (e) =>
                  _filter == 'Tất cả' ||
                  (_filter == 'Hoạt động' ? e.active : !e.active),
            )
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 20,
              runSpacing: 16,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.title,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Quản lý $singular trong hệ thống',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                AppButton(
                  label: 'Thêm $singular',
                  icon: const Icon(Icons.add, size: 20),
                  isFullWidth: false,
                  onPressed: widget.onAdd,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: wide ? 340 : 240,
                          child: TextField(
                            controller: _search,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: 'Tìm kiếm $singular...',
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      onPressed: () => setState(_search.clear),
                                      icon: const Icon(Icons.close),
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _filter,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.filter_list),
                            ),
                            items: const ['Tất cả', 'Hoạt động', 'Tạm ngưng']
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _filter = value!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${items.length} kết quả',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(36),
                        child: Center(
                          child: Text(
                            'Không tìm thấy dữ liệu phù hợp.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      ...items.map(
                        (item) => _ItemRow(
                          item: item,
                          icon: section.icon,
                          thumbnail:
                              widget.thumbnailLoader == null || item.id == null
                              ? null
                              : () => widget.thumbnailLoader!(item),
                          onEdit: () => widget.onEdit(item),
                          onToggle: () => widget.controller.toggle(item),
                          onDelete: () => _delete(item),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Ảnh thumbnail cho một dòng danh sách; biểu tượng mặc định khi chưa có ảnh,
/// đang tải, lỗi, hoặc mục này không có khái niệm ảnh.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.icon, required this.loader});

  final IconData icon;
  final Future<Uint8List?> Function()? loader;

  Widget get _fallback => CircleAvatar(
    backgroundColor: AppColors.primaryContainer,
    child: Icon(icon, color: AppColors.primary, size: 20),
  );

  @override
  Widget build(BuildContext context) {
    final load = loader;
    if (load == null) return _fallback;
    return FutureBuilder<Uint8List?>(
      future: load(),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) return _fallback;
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Image.memory(bytes, fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.icon,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    this.thumbnail,
  });

  final AdminItem item;
  final IconData icon;
  final VoidCallback onEdit, onToggle, onDelete;
  final Future<Uint8List?> Function()? thumbnail;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Divider(height: 1),
      ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        leading: _Thumbnail(icon: icon, loader: thumbnail),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          item.extra.trim().isEmpty
              ? item.detail
              : '${item.detail} · ${item.extra}',
        ),
        trailing: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (MediaQuery.sizeOf(context).width > 600)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: item.active
                      ? AppColors.successContainer
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.active ? 'Hoạt động' : 'Tạm ngưng',
                  style: TextStyle(
                    color: item.active
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            PopupMenuButton<String>(
              tooltip: 'Thao tác',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'toggle') onToggle();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(item.active ? 'Tạm ngưng' : 'Kích hoạt'),
                ),
                const PopupMenuItem(value: 'delete', child: Text('Xóa')),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
