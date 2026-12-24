import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../application/assistant_controller.dart';

/// Ô nhập câu hỏi kèm bộ đếm ký tự.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.controller});

  final AssistantController controller;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final question = _text.text;
    if (!widget.controller.canSend ||
        !AssistantController.isValidQuestion(question)) {
      return;
    }
    _text.clear();
    unawaited(widget.controller.send(question));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _text,
        builder: (context, value, _) {
          // Đếm theo ký tự Unicode, giống cách server kiểm tra.
          final length = value.text.trim().runes.length;
          final tooLong = length > AssistantController.maxQuestionLength;
          final blocked = widget.controller.isQuotaBlocked;
          final quotaLine = widget.controller.quotaLine;
          final canSend =
              widget.controller.canSend &&
              AssistantController.isValidQuestion(value.text);
          final row = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  enabled: !blocked,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Hỏi về đồ trong tủ, món nên nấu...',
                    counterText:
                        '$length/${AssistantController.maxQuestionLength}',
                    counterStyle: TextStyle(
                      color: tooLong
                          ? AppColors.danger
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Gửi',
                color: AppColors.primary,
                onPressed: canSend ? _send : null,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row,
              if (quotaLine != null)
                Text(
                  quotaLine,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: blocked ? AppColors.danger : AppColors.textSecondary,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
