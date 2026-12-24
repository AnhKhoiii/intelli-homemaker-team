import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

const _encoder = JsonEncoder.withIndent('  ');

/// Chuỗi JSON thụt lề, giữ nguyên thứ tự khóa của map.
String prettyJson(Object? value) => _encoder.convert(value);

String _normalize(String text) => text.replaceAll('\r\n', '\n');

/// So [actual] với file mẫu `test/goldens/<path>` từng ký tự (sau khi đổi
/// `\r\n` thành `\n`). Chỉ ghi lại file mẫu khi đặt `UPDATE_GOLDENS=1`.
void expectGolden(String path, String actual) {
  final file = File('test/goldens/$path');
  final normalized = _normalize(actual);
  if (Platform.environment['UPDATE_GOLDENS'] == '1') {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(normalized);
    return;
  }
  expect(
    file.existsSync(),
    isTrue,
    reason: 'Thiếu file mẫu $path. Chạy với UPDATE_GOLDENS=1 để chụp.',
  );
  expect(normalized, _normalize(file.readAsStringSync()), reason: path);
}
