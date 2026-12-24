import 'package:flutter/material.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../settings/application/recipes_controller.dart';
import '../../settings/domain/recipe.dart';
import '../../settings/presentation/recipe_detail_screen.dart';
import '../../settings/presentation/widgets/recipe_card.dart';

class ExploreRecipesScreen extends StatefulWidget {
  const ExploreRecipesScreen({super.key, required this.recipesController});

  final RecipesController recipesController;

  @override
  State<ExploreRecipesScreen> createState() => _ExploreRecipesScreenState();
}

class _ExploreRecipesScreenState extends State<ExploreRecipesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _isLoading = false;
  List<Recipe> _publicRecipes = [];

  @override
  void initState() {
    super.initState();
    _fetchPublicRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPublicRecipes() async {
    setState(() => _isLoading = true);
    final repo = widget.recipesController.mealRecipeRepository;
    if (repo != null) {
      try {
        final list = await repo.listPublicRecipes(
          search: _query.isNotEmpty ? _query : null,
        );
        if (mounted) {
          setState(() {
            _publicRecipes = list;
            _isLoading = false;
          });
        }
        return;
      } catch (_) {}
    }

    // Fallback: mock / local recipes
    if (mounted) {
      setState(() {
        _publicRecipes = widget.recipesController.recipes.where((r) {
          final q = _query.trim().toLowerCase();
          return q.isEmpty ||
              r.name.toLowerCase().contains(q) ||
              r.mealType.toLowerCase().contains(q);
        }).toList();
        _isLoading = false;
      });
    }
  }

  void _openRecipe(Recipe recipe) {
    widget.recipesController.selectRecipe(recipe.id);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          recipe: recipe,
          recipesController: widget.recipesController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Khám phá công thức'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: AppSpacing.page.copyWith(top: AppSpacing.sm),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _fetchPublicRecipes(),
                onChanged: (val) {
                  _query = val;
                  _fetchPublicRecipes();
                },
                decoration: InputDecoration(
                  labelText: 'Tìm công thức cộng đồng',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Xóa tìm kiếm',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            _query = '';
                            _fetchPublicRecipes();
                          },
                        ),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _publicRecipes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.travel_explore,
                            size: 56,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            _query.isEmpty
                                ? 'Chưa có công thức công khai nào.'
                                : 'Không tìm thấy công thức phù hợp.',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final columns = width >= 900
                            ? 4
                            : width >= 600
                            ? 3
                            : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: width < 380 ? 0.66 : 0.72,
                              ),
                          itemCount: _publicRecipes.length,
                          itemBuilder: (context, index) {
                            final recipe = _publicRecipes[index];
                            return Stack(
                              children: [
                                RecipeCard(
                                  recipe: recipe,
                                  onTap: () => _openRecipe(recipe),
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.bookmark_border,
                                      color: AppColors.primary,
                                    ),
                                    tooltip: 'Lưu công thức',
                                    onPressed: () async {
                                      try {
                                        await widget.recipesController
                                            .toggleBookmark(
                                              recipe.id,
                                              isBookmarked: false,
                                            );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Đã lưu "${recipe.name}"',
                                              ),
                                            ),
                                          );
                                        }
                                      } catch (_) {}
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
