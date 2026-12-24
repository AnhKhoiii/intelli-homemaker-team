import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';

const double kAssistantLauncherSize = 56.0;
const double kAssistantLauncherBottomReserve = 80.0;
const double _kIdleOpacity = 0.94;

const Size _kLauncherButtonSize = Size.square(kAssistantLauncherSize);

bool _isOnLeftHalf(double dx, double buttonWidth, double screenWidth) =>
    dx + buttonWidth / 2 < screenWidth / 2;

/// Đưa vị trí nút về mép trái hoặc phải gần nhất, giữ trong vùng an toàn.
Offset snapToEdge(
  Offset position,
  Size screen,
  Size button,
  EdgeInsets insets,
) {
  final minX = insets.left + AppSpacing.md;
  final maxX = (screen.width - insets.right - button.width - AppSpacing.md)
      .clamp(minX, double.infinity);

  final minY = insets.top + AppSpacing.md;
  final maxY =
      (screen.height -
              insets.bottom -
              kAssistantLauncherBottomReserve -
              button.height)
          .clamp(minY, double.infinity);

  final targetX = _isOnLeftHalf(position.dx, button.width, screen.width)
      ? minX
      : maxX;
  final targetY = position.dy.clamp(minY, maxY).toDouble();

  return Offset(targetX, targetY);
}

/// Nút nổi kéo thả để mở trợ lý bếp trên mọi màn hình khi đã đăng nhập.
class AssistantLauncher extends StatefulWidget {
  const AssistantLauncher({
    super.key,
    required this.action,
    required this.child,
  });

  final ValueListenable<VoidCallback?> action;
  final Widget child;

  @override
  State<AssistantLauncher> createState() => _AssistantLauncherState();
}

class _AssistantLauncherState extends State<AssistantLauncher> {
  bool _dockedLeft = false;
  double? _dockedY;
  Offset? _dragPosition;

  bool get _isDragging => _dragPosition != null;

  @override
  void initState() {
    super.initState();
    widget.action.addListener(_onActionChanged);
  }

  @override
  void didUpdateWidget(AssistantLauncher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.action != widget.action) {
      oldWidget.action.removeListener(_onActionChanged);
      widget.action.addListener(_onActionChanged);
      _onActionChanged();
    }
  }

  @override
  void dispose() {
    widget.action.removeListener(_onActionChanged);
    super.dispose();
  }

  void _onActionChanged() {
    if (widget.action.value == null && _isDragging) {
      setState(() {
        _dragPosition = null;
      });
    }
  }

  Offset _clampToBounds(Offset position, Size screen, EdgeInsets insets) {
    final maxX = (screen.width - insets.right - kAssistantLauncherSize).clamp(
      insets.left,
      double.infinity,
    );
    final maxY = (screen.height - insets.bottom - kAssistantLauncherSize).clamp(
      insets.top,
      double.infinity,
    );
    return Offset(
      position.dx.clamp(insets.left, maxX).toDouble(),
      position.dy.clamp(insets.top, maxY).toDouble(),
    );
  }

  void _finishDrag(Size screen, EdgeInsets insets) {
    final dragPosition = _dragPosition;
    if (dragPosition == null) return;
    final snapped = snapToEdge(
      dragPosition,
      screen,
      _kLauncherButtonSize,
      insets,
    );
    setState(() {
      _dockedLeft = _isOnLeftHalf(
        dragPosition.dx,
        kAssistantLauncherSize,
        screen.width,
      );
      _dockedY = snapped.dy;
      _dragPosition = null;
    });
  }

  /// Phương án không cần kéo: chuyển nút sang mép đối diện bằng nhấn giữ hoặc
  /// hành động trợ năng.
  void _moveToOppositeEdge(double currentY) {
    HapticFeedback.selectionClick();
    setState(() {
      _dockedLeft = !_dockedLeft;
      _dockedY = currentY;
      _dragPosition = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ValueListenableBuilder<VoidCallback?>(
          valueListenable: widget.action,
          builder: (context, onPressed, _) {
            if (onPressed == null) {
              return const SizedBox.shrink();
            }

            final screen = MediaQuery.sizeOf(context);
            final insets = MediaQuery.paddingOf(context);
            final disableAnimations = MediaQuery.disableAnimationsOf(context);
            final defaultY =
                screen.height -
                insets.bottom -
                kAssistantLauncherBottomReserve -
                kAssistantLauncherSize;
            final clamped = _dragPosition != null
                ? _clampToBounds(_dragPosition!, screen, insets)
                : snapToEdge(
                    Offset(
                      _dockedLeft ? 0 : screen.width,
                      _dockedY ?? defaultY,
                    ),
                    screen,
                    _kLauncherButtonSize,
                    insets,
                  );
            final isOnLeft = _isDragging
                ? _isOnLeftHalf(
                    clamped.dx,
                    kAssistantLauncherSize,
                    screen.width,
                  )
                : _dockedLeft;
            final moveLabel = isOnLeft
                ? 'Chuyển sang mép phải'
                : 'Chuyển sang mép trái';

            return AnimatedPositioned(
              duration: _isDragging || disableAnimations
                  ? Duration.zero
                  : AppDurations.normal,
              curve: Curves.easeOutCubic,
              left: clamped.dx,
              top: clamped.dy,
              child: RepaintBoundary(
                child: Semantics(
                  container: true,
                  label: 'Mở trợ lý bếp',
                  hint: 'Nhấn giữ để ${moveLabel.toLowerCase()}',
                  button: true,
                  customSemanticsActions: {
                    CustomSemanticsAction(label: moveLabel): () =>
                        _moveToOppositeEdge(clamped.dy),
                  },
                  child: GestureDetector(
                    onPanStart: (_) {
                      setState(() {
                        _dragPosition = clamped;
                      });
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        _dragPosition = _clampToBounds(
                          (_dragPosition ?? clamped) + details.delta,
                          screen,
                          insets,
                        );
                      });
                    },
                    onPanEnd: (_) => _finishDrag(screen, insets),
                    onPanCancel: () => _finishDrag(screen, insets),
                    child: AnimatedOpacity(
                      duration: disableAnimations
                          ? Duration.zero
                          : AppDurations.fast,
                      opacity: _isDragging ? 1.0 : _kIdleOpacity,
                      child: Material(
                        color: AppColors.primary,
                        elevation: _isDragging
                            ? AppElevation.prominent
                            : AppElevation.card,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onPressed,
                          onLongPress: () => _moveToOppositeEdge(clamped.dy),
                          child: const SizedBox(
                            width: kAssistantLauncherSize,
                            height: kAssistantLauncherSize,
                            child: Icon(
                              Icons.chat_bubble_outline,
                              color: AppColors.onPrimary,
                              size: AppIconSize.lg,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
