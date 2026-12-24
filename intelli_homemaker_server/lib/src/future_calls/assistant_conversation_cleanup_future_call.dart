import 'package:intelli_homemaker_server/src/services/assistant/assistant_conversations.dart';
import 'package:serverpod/serverpod.dart';

/// Dọn định kỳ các cuộc trò chuyện trợ lý không dùng quá 30 ngày.
class AssistantConversationCleanupFutureCall extends FutureCall {
  static const String scheduleIdentifier = 'assistant-conversation-cleanup';
  static const Duration retention = Duration(days: 30);
  static const Duration interval = Duration(days: 1);

  final AssistantConversations _conversations = AssistantConversations();

  Future<void> cleanup(Session session) async {
    final cutoff = DateTime.now().toUtc().subtract(retention);
    final deleted = await _conversations.deleteUnusedSince(session, cutoff);
    session.log(
      'assistant.cleanup deleted=$deleted',
      level: LogLevel.info,
    );
  }
}
