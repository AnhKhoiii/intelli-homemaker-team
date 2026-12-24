/// Cài đặt trợ lý của từng người dùng.
abstract interface class AssistantSettingsRepository {
  /// Đọc cài đặt cho phép AI đề xuất thêm món chưa lưu công thức vào lịch ăn.
  Future<bool> getAllowUnsavedMealPlan();

  /// Cập nhật cài đặt cho phép AI đề xuất thêm món chưa lưu công thức vào lịch ăn.
  Future<bool> updateAllowUnsavedMealPlan(bool allow);
}
