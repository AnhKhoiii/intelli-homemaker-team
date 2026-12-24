import 'package:flutter/material.dart';

import '../../fridge/application/fridge_controller.dart';
import '../../fridge/presentation/fridge_screen.dart';
import '../../fridge/presentation/reminders_screen.dart';
import '../../home/application/home_controller.dart';
import '../../home/presentation/home_screen.dart';
import '../../meal_plan/application/meal_plan_controller.dart';
import '../../meal_plan/presentation/meal_plan_screen.dart';
import '../../../shared/data/image_repository.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/data/account_repository.dart';
import '../../settings/presentation/pages/edit_profile_screen.dart';
import '../../settings/presentation/widgets/profile_card.dart';
import '../../tasks/application/tasks_controller.dart';
import '../../tasks/domain/task_item.dart';
import '../../tasks/presentation/tasks_screen.dart';
import 'personal_calendar_screen.dart';
import 'personal_notifications_screen.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';

class PersonalScreen extends StatelessWidget {
  const PersonalScreen({
    super.key,
    required this.homeController,
    required this.fridgeController,
    required this.mealPlanController,
    required this.settingsController,
    required this.tasksController,
    required this.accountRepository,
    required this.imageRepository,
  });

  final HomeController homeController;
  final FridgeController fridgeController;
  final MealPlanController mealPlanController;
  final SettingsController settingsController;
  final TasksController tasksController;
  final AccountRepository accountRepository;
  final ImageRepository imageRepository;

  Future<void> _openTasks(BuildContext context) async {
    await tasksController.setScope(TaskScope.personal);
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TasksScreen(controller: tasksController),
      ),
    );
    if (context.mounted) {
      homeController.load();
    }
  }

  Future<void> _openFridge(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FridgeScreen(
          controller: fridgeController,
          onOpenReminders: () => _openReminders(context),
        ),
      ),
    );
    if (context.mounted) {
      homeController.load();
    }
  }

  void _openReminders(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RemindersScreen(
          controller: fridgeController,
          onNavigateToFridge: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _openMealPlan(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MealPlanScreen(controller: mealPlanController),
      ),
    );
    if (context.mounted) {
      homeController.load();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settingsController,
    builder: (context, _) => HomeScreen(
      controller: homeController,
      onOpenTasks: () => _openTasks(context),
      onOpenFridge: () => _openFridge(context),
      onOpenPlan: () => _openMealPlan(context),
      topContent: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (settingsController.profile case final profile?)
            ProfileCard(
              profile: profile,
              onTap: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => EditProfileScreen(
                      accountRepository: accountRepository,
                      imageRepository: imageRepository,
                    ),
                  ),
                );
                if (context.mounted) {
                  settingsController.load();
                  homeController.load();
                }
              },
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Không gian cá nhân',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _PersonalAction(
                icon: Icons.checklist_outlined,
                label: 'Công việc',
                onTap: () => _openTasks(context),
              ),
              _PersonalAction(
                icon: Icons.calendar_month_outlined,
                label: 'Lịch cá nhân',
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const PersonalCalendarScreen(),
                  ),
                ),
              ),
              _PersonalAction(
                icon: Icons.notifications_none_outlined,
                label: 'Thông báo',
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const PersonalNotificationsScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    ),
  );
}

class _PersonalAction extends StatelessWidget {
  const _PersonalAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 112,
    child: Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(height: AppSpacing.xs),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}
