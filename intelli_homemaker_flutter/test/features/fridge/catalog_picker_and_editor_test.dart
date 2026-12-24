import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/food_catalog_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/catalog_food_picker_sheet.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart';

void main() {
  group('CatalogFoodPickerSheet & FridgeItemEditorSheet', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() async {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
      await controller.load();
    });

    testWidgets(
      'CatalogFoodPickerSheet displays admin catalog and marks existing items',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CatalogFoodPickerSheet(
                controller: controller,
                onSelectFood: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chọn thực phẩm'), findsOneWidget);
        expect(find.text('Tìm trong danh mục thực phẩm'), findsOneWidget);

        // Existing item should show already in fridge tag
        expect(find.text('Đã có trong tủ lạnh'), findsWidgets);
      },
    );

    testWidgets(
      'CatalogFoodPickerSheet searches catalog and routes unadded food to onSelectFood',
      (tester) async {
        FoodCatalogItem? selectedFood;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CatalogFoodPickerSheet(
                controller: controller,
                onSelectFood: (food) {
                  selectedFood = food;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Search for 'Cà chua' (in catalog, not in inventory)
        await tester.enterText(find.byType(TextField), 'Cà chua');
        await tester.pumpAndSettle();

        final foodTile = find.widgetWithText(InkWell, 'Cà chua');
        expect(foodTile, findsOneWidget);

        // Tap Cà chua tile (unadded)
        await tester.tap(foodTile);
        await tester.pumpAndSettle();

        expect(selectedFood, isNotNull);
        expect(selectedFood!.id, 'food_tomato');
      },
    );

    testWidgets(
      'CatalogFoodPickerSheet routes already added food to onSelectExistingItemForEdit',
      (tester) async {
        FridgeItem? existingItemForEdit;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CatalogFoodPickerSheet(
                controller: controller,
                onSelectFood: (_) {},
                onSelectExistingItemForEdit: (existing) {
                  existingItemForEdit = existing;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Sữa tươi is already in inventory
        expect(find.text('Sữa tươi'), findsOneWidget);
        await tester.tap(find.text('Sữa tươi'));
        await tester.pumpAndSettle();

        expect(existingItemForEdit, isNotNull);
        expect(existingItemForEdit!.foodId, 'food_milk');
      },
    );

    testWidgets(
      'CatalogFoodPickerSheet shows admin request text when search has no match',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CatalogFoodPickerSheet(
                controller: controller,
                onSelectFood: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'món-không-có');
        await tester.pumpAndSettle();

        expect(
          find.text('Chưa có trong danh mục — nhờ admin thêm'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FridgeItemEditorSheet hides quantity for non-quantity catalog items',
      (tester) async {
        final iceCatalogItem = controller.catalogFoods.firstWhere(
          (f) => f.id == 'food_ice',
        );
        expect(iceCatalogItem.tracksQuantity, isFalse);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FridgeItemEditorSheet(
                controller: controller,
                catalogItem: iceCatalogItem,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Thêm Đá viên'), findsOneWidget);
        expect(find.text('Số lượng'), findsNothing);
        expect(find.text('Ngày hết hạn'), findsOneWidget);
        expect(find.text('Ghi chú'), findsOneWidget);
      },
    );

    testWidgets(
      'FridgeItemEditorSheet retains draft and shows error message on duplicate add',
      (tester) async {
        final milkCatalogItem = controller.catalogFoods.firstWhere(
          (f) => f.id == 'food_milk',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FridgeItemEditorSheet(
                controller: controller,
                catalogItem: milkCatalogItem,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Enter note
        await tester.enterText(
          find.byType(TextField).last,
          'Ghi chú thử nghiệm',
        );
        await tester.pumpAndSettle();

        // Save
        await tester.tap(find.text('Lưu vào tủ lạnh'));
        await tester.pumpAndSettle();

        // Expect duplicate error message
        expect(
          find.text(
            'Thực phẩm này đã có trong tủ lạnh. Hãy cập nhật mục hiện có thay vì tạo bản sao.',
          ),
          findsOneWidget,
        );

        // Draft note is retained
        expect(find.text('Ghi chú thử nghiệm'), findsOneWidget);
      },
    );

    testWidgets(
      'FridgeItemEditorSheet has read-only food details and no delete button',
      (tester) async {
        final existingItem = controller.items.first;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FridgeItemEditorSheet(
                controller: controller,
                itemToEdit: existingItem,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Only quantity & note fields are editable (food name/category are read-only)
        expect(
          find.byType(TextField),
          findsNWidgets(existingItem.quantity != null ? 2 : 1),
        );
        expect(find.widgetWithText(TextField, existingItem.name), findsNothing);
        // No delete button
        expect(find.textContaining('Xóa'), findsNothing);
      },
    );
  });
}
