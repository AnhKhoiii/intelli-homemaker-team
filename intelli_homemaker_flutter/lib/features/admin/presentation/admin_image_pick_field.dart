import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../shared/theme/app_theme.dart';
import '../domain/admin_item.dart';

/// Ô chọn ảnh trong hộp thoại thêm/sửa. Chỉ giữ ảnh trong bộ nhớ và báo lên
/// [onChanged]; ảnh được đẩy lên server sau khi bản ghi đã có id.
class AdminImagePickField extends StatefulWidget {
  const AdminImagePickField({
    super.key,
    required this.onChanged,
    this.existingImage,
  });

  final ValueChanged<Uint8List?> onChanged;

  /// Ảnh đang lưu trên server khi sửa một mục đã có ảnh. Chỉ dùng để xem
  /// trước; chưa chọn ảnh mới thì [onChanged] vẫn không được gọi, nên không
  /// tự ý tải lại ảnh y hệt lên server.
  final Future<Uint8List?>? existingImage;

  @override
  State<AdminImagePickField> createState() => _AdminImagePickFieldState();
}

class _AdminImagePickFieldState extends State<AdminImagePickField> {
  final _picker = ImagePicker();
  Uint8List? _bytes;
  String? _fileName;
  String? _error;
  bool _loadingExisting = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingImage;
    if (existing != null) {
      _loadingExisting = true;
      existing.then((bytes) {
        if (!mounted) return;
        setState(() {
          _loadingExisting = false;
          // Chỉ dùng làm xem trước; không gọi onChanged vì đây không phải
          // ảnh admin vừa chọn.
          if (!_changed && bytes != null) _bytes = bytes;
        });
      });
    }
  }

  Future<void> _pick() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.lengthInBytes > adminMaxImageBytes) {
      setState(() => _error = 'Ảnh tối đa 2MB.');
      return;
    }
    setState(() {
      _changed = true;
      _bytes = bytes;
      _fileName = file.name;
      _error = null;
    });
    widget.onChanged(bytes);
  }

  void _clear() {
    setState(() {
      _changed = true;
      _bytes = null;
      _fileName = null;
      _error = null;
    });
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 56,
          height: 56,
          child: _bytes == null
              ? const ColoredBox(
                  color: AppColors.primaryContainer,
                  child: Icon(Icons.image_outlined, color: AppColors.primary),
                )
              : Image.memory(_bytes!, fit: BoxFit.cover),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _loadingExisting
                  ? 'Đang tải ảnh hiện có...'
                  : _fileName ??
                        (_bytes != null
                            ? 'Ảnh hiện tại (bấm Chọn ảnh để thay)'
                            : 'Chưa chọn ảnh (PNG, JPEG, GIF, WebP, tối đa 2MB)'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
          ],
        ),
      ),
      TextButton(onPressed: _pick, child: const Text('Chọn ảnh')),
      if (_bytes != null)
        IconButton(
          tooltip: 'Bỏ ảnh',
          onPressed: _clear,
          icon: const Icon(Icons.close),
        ),
    ],
  );
}
