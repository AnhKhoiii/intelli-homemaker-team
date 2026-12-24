import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/utils/app_image_cache.dart';
import '../../domain/recipe.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
  });

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Xem công thức ${recipe.name}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.04),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final hasBoundedHeight = constraints.hasBoundedHeight;
              final imageSection = ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: _buildRecipeImage(expand: hasBoundedHeight),
              );
              final author = recipe.authorName?.trim();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: hasBoundedHeight
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  if (hasBoundedHeight)
                    Expanded(child: imageSection)
                  else
                    imageSection,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          recipe.mealType.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          recipe.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                author != null && author.isNotEmpty
                                    ? 'Của $author'
                                    : 'Thành viên gia đình',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          recipe.lastUsed != null
                              ? 'Dùng ${recipe.lastUsed}'
                              : '${recipe.prepTimeMinutes ?? 15} phút',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeImage({bool expand = false}) {
    final targetHeight = expand ? double.infinity : 128.0;
    return FutureBuilder<Uint8List?>(
      future: AppImageCache.getMealRecipeImage(recipe.id),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            height: targetHeight,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) =>
                _buildPlaceholderImage(height: targetHeight),
          );
        }
        if (recipe.imageAsset != null) {
          return Image.asset(
            recipe.imageAsset!,
            height: targetHeight,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) =>
                _buildPlaceholderImage(height: targetHeight),
          );
        }
        return _buildPlaceholderImage(height: targetHeight);
      },
    );
  }

  Widget _buildPlaceholderImage({double height = 128.0}) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.surfaceVariant,
      child: const Center(
        child: Icon(Icons.restaurant_menu, color: AppColors.primary, size: 42),
      ),
    );
  }
}
