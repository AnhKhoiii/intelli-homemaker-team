/// Các hằng số giới hạn mà khuôn JSON và phần đọc câu trả lời cùng dùng.
///
/// Server luôn tự cắt theo các số này, không dựa vào dịch vụ AI.
abstract final class AssistantLimits {
  /// Mọi lượt gọi AI của một câu hỏi phải xong trong chừng này, tính từ lúc
  /// server nhận câu hỏi. Phải nhỏ hơn thời gian chờ của app (`client.dart`,
  /// 60 giây) ít nhất 10 giây, dành cho mạng và ghi lịch sử.
  static const Duration askBudget = Duration(seconds: 50);

  /// Còn ít hơn chừng này trước một lượt gọi AI thì không gọi nữa.
  static const Duration minAiCallTime = Duration(seconds: 3);

  static const int maxQuestionLength = 500;
  static const int maxReplyLength = 2000;
  static const int maxFridgeItems = 200;
  static const int maxSuggestions = 3;
  static const int maxReasonLength = 300;
  static const int maxIngredientNames = 20;
  static const int maxUnitNames = 50;
  static const int maxActions = 3;
  static const int maxTaskTitleLength = 150;
  static const int maxTaskDescriptionLength = 1000;
  static const int maxRecipeNameLength = 150;
  static const int maxRecipeDescriptionLength = 1000;
  static const int maxRecipeStepLength = 500;
  static const int maxRecipeSteps = 20;
  static const int maxRecipeIngredients = 30;
  static const int maxRecipePrepMinutes = 1440;
  static const int maxRecipeServings = 100;

  /// Đề xuất chỉ nhận ngày trong khoảng hôm nay tới chừng này ngày nữa.
  static const int maxActionDaysAhead = 60;

  static const Set<String> mealTypes = {
    'breakfast',
    'lunch',
    'dinner',
    'snack',
  };
}
