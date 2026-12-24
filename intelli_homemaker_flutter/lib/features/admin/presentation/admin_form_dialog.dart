import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'admin_image_pick_field.dart';

/// Một ô trong form quản trị. Kết quả trả về theo đúng thứ tự các ô.
sealed class AdminFormField {
  const AdminFormField(this.label);

  final String label;
}

class AdminTextField extends AdminFormField {
  const AdminTextField(
    super.label, {
    this.initial = '',
    this.required = true,
  });

  final String initial;
  final bool required;
}

class AdminChoiceField extends AdminFormField {
  const AdminChoiceField(
    super.label, {
    required this.options,
    this.initialKey = '',
  });

  final List<({String key, String label})> options;
  final String initialKey;
}

class AdminFormResult {
  const AdminFormResult({
    required this.values,
    this.image,
    this.removeImage = false,
  });

  /// Giá trị từng ô theo thứ tự khai báo (ô chọn trả về khóa đã chọn).
  final List<String> values;
  final Uint8List? image;
  final bool removeImage;
}

/// Hiện form thêm/sửa dùng chung cho mọi mảng. Trả về `null` nếu admin hủy.
Future<AdminFormResult?> showAdminForm(
  BuildContext context, {
  required String title,
  required List<AdminFormField> fields,
  bool withImage = false,
  Future<Uint8List?>? existingImage,
}) => showDialog<AdminFormResult>(
  context: context,
  builder: (_) => _AdminFormDialog(
    title: title,
    fields: fields,
    withImage: withImage,
    existingImage: existingImage,
  ),
);

class _AdminFormDialog extends StatefulWidget {
  const _AdminFormDialog({
    required this.title,
    required this.fields,
    required this.withImage,
    required this.existingImage,
  });

  final String title;
  final List<AdminFormField> fields;
  final bool withImage;
  final Future<Uint8List?>? existingImage;

  @override
  State<_AdminFormDialog> createState() => _AdminFormDialogState();
}

class _AdminFormDialogState extends State<_AdminFormDialog> {
  final _form = GlobalKey<FormState>();
  late final List<TextEditingController?> _texts;
  late final List<String> _choices;
  Uint8List? _picked;
  bool _removeImage = false;

  @override
  void initState() {
    super.initState();
    _texts = [
      for (final f in widget.fields)
        f is AdminTextField ? TextEditingController(text: f.initial) : null,
    ];
    _choices = [
      for (final f in widget.fields) f is AdminChoiceField ? f.initialKey : '',
    ];
  }

  @override
  void dispose() {
    for (final c in _texts) {
      c?.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      AdminFormResult(
        values: [
          for (var i = 0; i < widget.fields.length; i++)
            _texts[i]?.text.trim() ?? _choices[i],
        ],
        image: _picked,
        removeImage: _removeImage,
      ),
    );
  }

  Widget _buildField(int i) {
    final field = widget.fields[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: switch (field) {
        AdminTextField() => TextFormField(
          controller: _texts[i],
          decoration: InputDecoration(labelText: field.label),
          validator: (value) =>
              field.required && (value?.trim().isEmpty ?? true)
              ? 'Vui lòng nhập ${field.label.toLowerCase()}'
              : null,
        ),
        AdminChoiceField() => DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _choices[i],
          decoration: InputDecoration(labelText: field.label),
          items: [
            for (final o in field.options)
              DropdownMenuItem<String>(value: o.key, child: Text(o.label)),
          ],
          onChanged: (value) => setState(() => _choices[i] = value ?? ''),
        ),
      },
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.fields.length; i++) _buildField(i),
              if (widget.withImage)
                AdminImagePickField(
                  existingImage: widget.existingImage,
                  onChanged: (bytes) {
                    _picked = bytes;
                    _removeImage = bytes == null;
                  },
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Lưu')),
    ],
  );
}
