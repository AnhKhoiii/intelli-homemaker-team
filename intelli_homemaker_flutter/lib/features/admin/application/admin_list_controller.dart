import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../domain/admin_errors.dart';
import '../domain/admin_item.dart';

/// Phần chung của mỗi mảng quản trị: danh sách, tìm kiếm và báo lỗi.
/// Mỗi mảng có controller riêng kế thừa lớp này.
abstract class AdminListController extends ChangeNotifier {
  final List<AdminItem> _items = [];

  /// Lỗi của thao tác gần nhất, `null` nếu thành công.
  String? errorMessage;

  List<AdminItem> get items => UnmodifiableListView(_items);

  /// Lấy danh sách mới từ nguồn dữ liệu.
  @protected
  Future<List<AdminItem>> fetch();

  Future<void> load() => runGuarded(refresh);

  List<AdminItem> search(String query) {
    final term = query.trim().toLowerCase();
    return _items
        .where(
          (item) => '${item.name} ${item.detail} ${item.extra}'
              .toLowerCase()
              .contains(term),
        )
        .toList();
  }

  /// Bật hoặc tắt hiển thị một dòng. Với thực phẩm, danh mục và công thức đây
  /// chỉ là cờ hiển thị trên màn hình, không gửi lên server.
  Future<void> toggle(AdminItem item) async {
    final i = _items.indexOf(item);
    if (i < 0) return;
    _items[i] = item.copyWith(active: !item.active);
    notifyListeners();
  }

  Future<void> remove(AdminItem item);

  /// Chạy [action], gom lỗi vào [errorMessage] rồi báo giao diện một lần.
  @protected
  Future<void> runGuarded(Future<void> Function() action) async {
    errorMessage = null;
    try {
      await action();
    } catch (e) {
      errorMessage = readableAdminError(e);
    }
    notifyListeners();
  }

  /// Tải lại danh sách trong một thao tác đang chạy; lỗi được ném lên để
  /// [runGuarded] gom.
  @protected
  Future<void> refresh() async => replaceItems(await fetch());

  @protected
  void replaceItems(List<AdminItem> list) {
    _items
      ..clear()
      ..addAll(list);
  }
}
