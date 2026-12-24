import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_response_schema.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/catalog_resolver.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';

/// Khuôn JSON của sổ đăng ký chuẩn.
final AssistantResponseSchema responseSchema = AssistantResponseSchema(
  AssistantActionRegistry.standard,
);

/// Đọc JSON của AI rồi đối chiếu danh mục, như `AssistantService` làm.
AssistantReply parseReply(
  String json, {
  required List<SuggestionCandidate> candidates,
  required List<String> expiringSoon,
  List<String> userMessages = const [],
  DateTime? now,
  bool allowUnsavedMealPlan = false,
  List<IndexedMealPlan> mealPlans = const [],
  List<IndexedFamilyTask> tasks = const [],
  List<FoodItem> catalog = const [],
  List<MeasuringUnit> units = const [],
}) {
  final parsed = AssistantReplyParser(AssistantActionRegistry.standard).parse(
    json,
    candidates: candidates,
    expiringSoon: expiringSoon,
    userMessages: userMessages,
    now: now,
    allowUnsavedMealPlan: allowUnsavedMealPlan,
    mealPlans: mealPlans,
    tasks: tasks,
  );
  return const CatalogResolver().resolve(
    parsed,
    catalog: catalog,
    units: units,
  );
}
