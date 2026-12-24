import '../../meal_plan/domain/meal_type.dart';
import '../domain/chat_message.dart';
import '../domain/fridge_proposal.dart';
import '../domain/quota_status.dart';

/// Kết quả thêm một món vào lịch ăn.
enum MealPlanAddResult {
  added,

  /// Bữa đó đã có món này rồi, không thêm lần nữa.
  alreadyPlanned,
}

/// Nguồn dữ liệu của trợ lý bếp. Lỗi được ném dưới dạng `AssistantFailure`.
abstract class AssistantRepository {
  /// Đã chọn gia đình để trợ lý đọc tủ lạnh hay chưa.
  bool get hasActiveFamily;

  /// Id gia đình đang dùng trong app. Màn chat chỉ đọc một lần lúc mở để
  /// chốt gia đình của cuộc trò chuyện.
  String? get activeFamilyId;

  Future<bool> getConsentStatus();

  Future<void> giveConsent();

  Future<void> revokeConsent();

  /// Lượt hỏi còn lại trong ngày.
  Future<QuotaStatus> getQuota();

  /// Gửi [question] trong cuộc trò chuyện [conversationId] (hoặc tạo mới nếu
  /// `null`), trả về câu trả lời. [recentRecipeIds] là công thức của các thẻ
  /// món đang hiện, mới nhất trước.
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  });

  /// Tìm món trong danh mục cho dòng chưa khớp.
  Future<List<FridgeFood>> searchFoods(String query);

  /// Ghi các dòng của [proposal] vào tủ. Ném [FridgeApplyFailure] khi lỗi.
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal);

  /// Danh sách cuộc trò chuyện của gia đình đang chọn, mới nhất trước.
  Future<List<ConversationSummary>> listConversations();

  /// Tải lại toàn bộ tin nhắn của một cuộc trò chuyện.
  Future<ConversationDetail> loadConversation(String id);

  /// Xóa một cuộc trò chuyện.
  Future<void> deleteConversation(String id);

  /// Thêm công thức [recipeId] (hoặc món tự do khi [recipeId] là `null`) vào
  /// bữa [mealType] ngày [date] trong lịch ăn của gia đình [familyGroupId].
  /// Lỗi được ném dưới dạng `AssistantFailure`.
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  });

  /// Cập nhật một bản ghi lịch ăn [entryId] của gia đình [familyGroupId].
  /// Lỗi được ném dưới dạng `AssistantFailure`.
  Future<void> updateMealPlanEntry({
    required String familyGroupId,
    required String entryId,
    required DateTime date,
    MealType? mealType,
    String? recipeId,
    String? dishName,
    bool isUnsavedMeal = false,
  });

  /// Xóa một bản ghi lịch ăn [entryId] của gia đình [familyGroupId].
  /// Lỗi được ném dưới dạng `AssistantFailure`.
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  });

  /// Đọc cài đặt cho phép AI đề xuất thêm món chưa lưu công thức vào lịch ăn.
  Future<bool> getAllowUnsavedMealPlan();

  /// Cập nhật cài đặt cho phép AI đề xuất thêm món chưa lưu công thức vào lịch ăn.
  Future<bool> updateAllowUnsavedMealPlan(bool allow);
}
