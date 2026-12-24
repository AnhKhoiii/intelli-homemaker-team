import 'package:flutter/material.dart';

import '../../application/action_proposal_controller.dart';
import '../../domain/assistant_failure.dart';
import '../../../tasks/domain/task_draft.dart';
import '../../domain/chat_message.dart';

/// Nội dung khung thẻ của một đề xuất khi còn ở trạng thái `pending`.
class ActionCardContent {
  const ActionCardContent({
    required this.title,
    required this.icon,
    required this.confirmLabel,
    required this.confirmIcon,
    this.danger,
  });

  final String title;
  final IconData icon;

  /// Nhãn và biểu tượng nút khi thẻ ở trạng thái `pending`.
  final String confirmLabel;
  final IconData confirmIcon;

  /// Khác `null` thì thẻ màu đỏ và hỏi lại trước khi xác nhận.
  final ({String dialogTitle, String target})? danger;
}

/// Một loại đề xuất của trợ lý: thẻ hiện gì và xác nhận làm gì. Lớp xử lý
/// không giữ trạng thái riêng, một bộ lớp phục vụ mọi thẻ của màn chat. Không
/// được ghi dữ liệu trong [content] hoặc [details].
abstract interface class ActionProposalHandler {
  AssistantActionKind get kind;

  ActionCardContent content(AssistantActionView action, DateTime now);

  /// Phần chi tiết dưới tiêu đề. Rỗng khi không có gì thêm.
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  );

  /// [chatContext] là context của màn chat, không phải của thẻ. Sau mỗi
  /// `await`, kiểm `chatContext.mounted` trước khi mở hộp thoại, hiện câu báo
  /// hoặc gọi callback.
  Future<void> confirm(BuildContext chatContext, AssistantActionView action);
}

/// Tên bản ghi đích để hiện trong thẻ và hộp thoại xóa: nhãn đích, rồi tiêu đề
/// đã bỏ thẻ điều khiển, rồi tên món.
String actionTargetName(AssistantActionView action) {
  final target = action.targetLabel?.trim() ?? '';
  if (target.isNotEmpty) return target;
  final title = action.title?.trim() ?? '';
  if (title.isNotEmpty) return stripTaskControlTags(title);
  return action.meal.name;
}

/// Hiện một câu kết quả bằng SnackBar của màn chat.
void showActionMessage(BuildContext chatContext, String text) {
  ScaffoldMessenger.of(chatContext)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Từ chối một đề xuất vì gia đình đã đổi, và báo bằng SnackBar.
void rejectFamilyChanged(
  ActionProposalController actions,
  BuildContext chatContext,
  AssistantActionView action,
) {
  actions.markFailed(action, AssistantFailure.familyChangedMessage);
  showActionMessage(chatContext, AssistantFailure.familyChangedMessage);
}
