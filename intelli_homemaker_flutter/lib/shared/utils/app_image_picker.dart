import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'file_picker.dart';

class SampleImageOption {
  const SampleImageOption({required this.name, required this.assetPath});

  final String name;
  final String assetPath;
}

const sampleImagePresets = [
  SampleImageOption(
    name: 'Bánh kếp (Pancakes)',
    assetPath: 'assets/images/meal_plan/pancakes.jpg',
  ),
  SampleImageOption(
    name: 'Mì Ý (Pasta)',
    assetPath: 'assets/images/meal_plan/pasta.jpg',
  ),
  SampleImageOption(
    name: 'Salad ngũ cốc (Power Bowl)',
    assetPath: 'assets/images/meal_plan/power_bowl.jpg',
  ),
];

/// Helper dialog to pick an image from device or choose a preset sample.
Future<Uint8List?> showImagePickerDialog(
  BuildContext context, {
  String title = 'Chọn ảnh',
}) async {
  return showDialog<Uint8List?>(
    context: context,
    builder: (dialogCtx) {
      return AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file, color: Colors.blue),
              title: const Text('Chọn tệp từ thiết bị'),
              subtitle: const Text('Định dạng PNG, JPEG, WebP (tối đa 2MB)'),
              onTap: () async {
                final bytes = await pickImageFile();
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx, bytes);
                }
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Hoặc chọn từ ảnh mẫu có sẵn:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            ...sampleImagePresets.map((sample) {
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    sample.assetPath,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(sample.name),
                onTap: () async {
                  try {
                    final data = await rootBundle.load(sample.assetPath);
                    final bytes = data.buffer.asUint8List(
                      data.offsetInBytes,
                      data.lengthInBytes,
                    );
                    if (dialogCtx.mounted) {
                      Navigator.pop(dialogCtx, bytes);
                    }
                  } catch (e) {
                    if (dialogCtx.mounted) {
                      ScaffoldMessenger.of(dialogCtx).showSnackBar(
                        SnackBar(content: Text('Không thể tải ảnh mẫu: $e')),
                      );
                    }
                  }
                },
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, null),
            child: const Text('Đóng'),
          ),
        ],
      );
    },
  );
}
