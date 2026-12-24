import 'package:flutter/material.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/widgets/app_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BrandMark(),
                  const SizedBox(height: AppSpacing.lg),
                  const _HeroIllustration(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Chăm sóc tổ ấm,\ndễ dàng hơn mỗi ngày',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 28,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Cùng gia đình sắp xếp công việc, bữa ăn và căn bếp trong một nơi.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(label: 'Đăng nhập', onPressed: onLogin),
                  const SizedBox(height: AppSpacing.sm),
                  AppOutlinedButton(
                    label: 'Tạo tài khoản',
                    onPressed: onRegister,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: const Icon(Icons.home_rounded, color: AppColors.primary),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(
        'Intelli Homemaker',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    ],
  );
}

class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Bữa ăn gia đình',
    image: true,
    child: AspectRatio(
      aspectRatio: 1.24,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.sheet),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/meal_plan/power_bowl.jpg',
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.12),
                    AppColors.textPrimary.withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
            const Positioned(
              left: 20,
              bottom: 18,
              child: Row(
                children: [
                  Icon(Icons.home_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Ấm áp hơn mỗi ngày',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              top: 18,
              right: 18,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(Icons.favorite_rounded, color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
