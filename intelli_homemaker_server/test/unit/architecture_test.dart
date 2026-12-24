import 'dart:io';

import 'package:test/test.dart';

/// Giữ quy ước SOLID của spec 0006: endpoint không truy cập database trực tiếp.
///
/// Danh sách miễn trừ ghi số dòng vi phạm hiện có của từng file. Số thực tế
/// phải bằng đúng số trong bảng, nên danh sách chỉ có thể ngắn đi.
const Map<String, int> dbAccessExemptions = {};

final RegExp _dbAccess = RegExp(r'\.db\b');

/// Đếm dòng không phải chú thích có truy cập `.db` trong [source].
int countDbAccessLines(String source) {
  var count = 0;
  for (final line in source.split('\n')) {
    if (line.trimLeft().startsWith('//')) continue;
    if (_dbAccess.hasMatch(line)) count++;
  }
  return count;
}

/// So số dòng vi phạm thực tế với bảng miễn trừ. Trả về danh sách lỗi.
List<String> checkDbAccess(
  Map<String, String> sourcesByFileName,
  Map<String, int> exemptions,
) {
  final problems = <String>[];
  for (final entry in sourcesByFileName.entries) {
    final actual = countDbAccessLines(entry.value);
    final allowed = exemptions[entry.key] ?? 0;
    if (actual > allowed) {
      problems.add(
        '${entry.key}: $actual dòng truy cập .db, cho phép $allowed. '
        'Đưa truy vấn vào service.',
      );
    } else if (actual < allowed) {
      problems.add(
        '${entry.key}: chỉ còn $actual dòng truy cập .db, bảng miễn trừ ghi '
        '$allowed. Cập nhật hoặc xóa mục miễn trừ.',
      );
    }
  }
  for (final name in exemptions.keys) {
    if (!sourcesByFileName.containsKey(name)) {
      problems.add('$name: có trong bảng miễn trừ nhưng không còn file.');
    }
  }
  return problems;
}

void main() {
  test('endpoints do not access the database directly', () {
    final sources = {
      for (final file in Directory(
        'lib/src/endpoints',
      ).listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          file.uri.pathSegments.last: file.readAsStringSync(),
    };

    expect(checkDbAccess(sources, dbAccessExemptions), isEmpty);
  });

  group('checkDbAccess', () {
    test('ignores comment lines', () {
      expect(
        checkDbAccess({'a.dart': '// Foo.db.find\n/// x.db\n'}, {}),
        isEmpty,
      );
    });

    test('fails on a new violation in a new endpoint', () {
      expect(checkDbAccess({'a.dart': 'Foo.db.find(s);'}, {}), hasLength(1));
    });

    test('fails when an exempt file gains another violation', () {
      final source = 'Foo.db.find(s);\nBar.db.find(s);';
      expect(checkDbAccess({'a.dart': source}, {'a.dart': 1}), hasLength(1));
    });

    test('fails when an exemption is no longer needed', () {
      expect(
        checkDbAccess({'a.dart': 'var x = 1;'}, {'a.dart': 1}),
        hasLength(1),
      );
      expect(checkDbAccess({}, {'a.dart': 1}), hasLength(1));
    });
  });
}
