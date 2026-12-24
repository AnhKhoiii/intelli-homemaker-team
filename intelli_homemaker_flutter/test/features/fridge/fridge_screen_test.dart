import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/fridge_screen.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/food_card.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/food_filter_bar.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart';

void main() {
  testWidgets('FoodFilterBar renders in isolation', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FoodFilterBar(
            categories: const ['Rau củ', 'Thịt'],
            selectedCategory: null,
            onCategorySelected: (_) {},
            onAddFoodPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tất cả'), findsOneWidget);
  });

  testWidgets('FoodCard renders in isolation', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 240,
              child: FoodCard(
                today: DateTime.utc(2026, 12, 7),
                item: FridgeItem(
                  id: 'item_1',
                  foodId: 'food_milk',
                  name: 'Sữa tươi',
                  iconKey: 'milk',
                  unitName: 'hộp',
                  quantity: 1,
                  note: '',
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sữa tươi'), findsOneWidget);
  });

  group('FridgeScreen (List mode & Search)', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() async {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
      await controller.load();
    });

    testWidgets(
      'renders app bar, inventory summary and item list',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: FridgeScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tủ lạnh'), findsOneWidget);
        expect(find.textContaining('loại'), findsOneWidget);

        expect(find.text('Sữa tươi'), findsWidgets);
        expect(find.text('Rau cải'), findsWidgets);
        expect(find.text('Trứng gà', skipOffstage: false), findsWidgets);
      },
    );

    testWidgets('search dropbar filters items in list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: FridgeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Open search bar
      final searchBar = find.text('Tìm trong tủ lạnh');
      expect(searchBar, findsOneWidget);
      await tester.tap(searchBar);
      await tester.pumpAndSettle();

      // Type query 'sữa'
      await tester.enterText(find.byType(TextField), 'sữa');
      await tester.pumpAndSettle();

      expect(find.text('Sữa tươi'), findsWidgets);
      expect(find.text('Trứng gà'), findsNothing);
    });

    testWidgets('tapping card opens detail sheet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: FridgeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      final milkCard = find.text('Sữa tươi').first;
      await tester.tap(milkCard);
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết thực phẩm'), findsOneWidget);
      expect(find.text('Sửa'), findsOneWidget);
    });

    testWidgets('renders two-column GridView, category pills and helper text', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: FridgeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Rau củ'), findsOneWidget);
      expect(find.text('Nhấn giữ thẻ để xem tùy chọn'), findsOneWidget);
    });

    testWidgets('selecting category pill filters items in GridView', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: FridgeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Rau củ' category chip
      await tester.tap(find.text('Rau củ'));
      await tester.pumpAndSettle();

      expect(controller.selectedCategory, 'Rau củ');
      expect(find.text('Rau cải'), findsWidgets);
      expect(find.text('Cà rốt'), findsWidgets);
      expect(find.text('Sữa tươi'), findsNothing);

      // Tap 'Tất cả' restores all items
      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();

      expect(controller.selectedCategory, isNull);
      expect(find.text('Sữa tươi'), findsWidgets);
    });

    testWidgets(
      'shows no-result state when search/filter has no match and clears filters',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: FridgeScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        controller.setSearchQuery('không-có-món-này');
        await tester.pumpAndSettle();

        expect(find.text('Không tìm thấy thực phẩm'), findsOneWidget);
        expect(find.text('Xóa bộ lọc'), findsOneWidget);

        await tester.tap(find.text('Xóa bộ lọc'));
        await tester.pumpAndSettle();

        expect(controller.searchQuery, isEmpty);
        expect(find.text('Sữa tươi'), findsWidgets);
      },
    );

    testWidgets(
      'shows inventory-empty state when inventory is completely empty',
      (tester) async {
        final emptyRepo = _EmptyFridgeRepository();
        final emptyController = FridgeController(repository: emptyRepo);
        await emptyController.load();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: FridgeScreen(controller: emptyController),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tủ lạnh chưa có thực phẩm'), findsOneWidget);
        expect(
          find.text(
            'Hãy thêm thực phẩm có sẵn trong danh mục admin để theo dõi.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FridgeItemEditorSheet allows decimal input with comma and choosing measuring unit when adding food',
      (tester) async {
        final newFood = controller.catalogFoods.firstWhere(
          (f) => !controller.items.any((item) => item.foodId == f.id),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FridgeItemEditorSheet(
                controller: controller,
                catalogItem: newFood,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '1,5');
        await tester.pumpAndSettle();

        expect(find.text('Đơn vị'), findsOneWidget);
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('kg').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Lưu vào tủ lạnh'));
        await tester.tap(find.text('Lưu vào tủ lạnh'));
        await tester.pumpAndSettle();

        final saved = controller.items.firstWhere(
          (i) => i.foodId == newFood.id,
        );
        expect(saved.quantity, 1.5);
        expect(saved.unitName, 'kg');
      },
    );
  });
}

class _EmptyFridgeRepository extends MockFridgeRepository {
  @override
  Future<List<FridgeItem>> getFridgeItems() async => [];
}
