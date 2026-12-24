import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../application/home_controller.dart';
import 'widgets/home_section_wrapper.dart';
import 'widgets/home_summary_cards.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenTasks,
    required this.onOpenFridge,
    required this.onOpenPlan,
    this.topContent,
  });

  final HomeController controller;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenFridge;
  final VoidCallback onOpenPlan;
  final Widget? topContent;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.summary == null && !widget.controller.isLoading) {
      widget.controller.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;

        if (controller.isLoading && controller.summary == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage != null && controller.summary == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.danger,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    controller.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.retry(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(120, 48),
                    ),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        final summary = controller.summary;
        if (summary == null) {
          return const SizedBox.shrink();
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              summary.userName.isNotEmpty
                  ? 'Xin chào, ${summary.userName}'
                  : 'Cá nhân',
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 16),
                child: UserAvatar(
                  isCurrentUser: true,
                  radius: 18,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => controller.load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.topContent != null) ...[
                            widget.topContent!,
                          ],
                          if (controller.errorMessage != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.dangerContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.warning_amber,
                                    color: AppColors.danger,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      controller.errorMessage!,
                                      style: const TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => controller.retry(),
                                    child: const Text('Thử lại'),
                                  ),
                                ],
                              ),
                            ),
                          HomeSectionWrapper(
                            title: 'Công việc',
                            icon: Icons.checklist_rounded,
                            actionLabel: 'Xem tất cả',
                            onActionTap: widget.onOpenTasks,
                            child: summary.openTasks.isEmpty
                                ? const Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Text(
                                          'Không có công việc nào cần làm.',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: summary.openTasks.map((task) {
                                      return TaskSummaryCard(
                                        task: task,
                                        onTap: widget.onOpenTasks,
                                      );
                                    }).toList(),
                                  ),
                          ),
                          HomeSectionWrapper(
                            title: 'Cần dùng sớm',
                            icon: Icons.kitchen_rounded,
                            accentColor: AppColors.warning,
                            actionLabel: 'Xem tủ lạnh',
                            onActionTap: widget.onOpenFridge,
                            child: summary.useSoonItems.isEmpty
                                ? const Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Text(
                                          'Tủ lạnh chưa có thực phẩm cần dùng gấp.',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: summary.useSoonItems.map((item) {
                                      return ExpiringFoodSummaryCard(
                                        item: item,
                                      );
                                    }).toList(),
                                  ),
                          ),
                          HomeSectionWrapper(
                            title: 'Bữa ăn hôm nay',
                            icon: Icons.restaurant_rounded,
                            actionLabel: 'Xem kế hoạch',
                            onActionTap: widget.onOpenPlan,
                            child: summary.upNextMeals.isEmpty
                                ? const Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Text(
                                          'Chưa có món ăn nào trong kế hoạch hôm nay.',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: summary.upNextMeals.map((meal) {
                                      return UpcomingMealSummaryCard(
                                        meal: meal,
                                      );
                                    }).toList(),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
