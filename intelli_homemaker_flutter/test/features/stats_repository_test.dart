import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/family/application/family_spaces_controller.dart';
import 'package:intelli_homemaker_flutter/features/family/data/mock_family_repository.dart';
import 'package:intelli_homemaker_flutter/features/stats/data/mock_stats_repository.dart';
import 'package:intelli_homemaker_flutter/features/stats/data/monthly_stat_mapper.dart';
import 'package:intelli_homemaker_flutter/features/stats/data/serverpod_stats_repository.dart';
import 'package:intelli_homemaker_flutter/features/stats/domain/monthly_food_stat.dart';
import 'package:intelli_homemaker_flutter/features/stats/presentation/stats_screen.dart';
import 'package:intelli_homemaker_flutter/shared/theme/app_theme.dart';

class _FakeStatsEndpoint extends Fake implements protocol.EndpointFridgeStats {
  int? year;
  int? month;
  protocol.UuidValue? familyId;

  @override
  Future<List<protocol.FridgeFoodMonthlyStat>> getMonthlyStats(
    protocol.UuidValue familyGroupId, {
    required int year,
    required int month,
  }) async {
    familyId = familyGroupId;
    this.year = year;
    this.month = month;
    return [
      protocol.FridgeFoodMonthlyStat(
        foodItem: protocol.FoodItem(
          id: protocol.UuidValue.fromString(
            '018e0000-0000-7000-8000-000000000088',
          ),
          name: 'Sữa tươi',
        ),
        unitName: 'hộp',
        openingQuantity: 1,
        totalAdded: 4,
        totalConsumed: 2,
        closingQuantity: 3,
        entries: [
          protocol.FridgeStatEntry(
            timestamp: DateTime(2026, 12, 3, 8, 5),
            quantityChange: 4,
            unitName: 'hộp',
          ),
        ],
      ),
    ];
  }
}

class _FakeClient extends Fake implements protocol.Client {
  _FakeClient(this.fridgeStats);

  @override
  final protocol.EndpointFridgeStats fridgeStats;
}

void main() {
  test(
    'ServerpodStatsRepository maps the server rows and forwards the query',
    () async {
      final endpoint = _FakeStatsEndpoint();
      final repo = ServerpodStatsRepository(client: _FakeClient(endpoint));

      final stats = await repo.getMonthlyStats(
        familyId: '018e0000-0000-7000-8000-000000000001',
        year: 2026,
        month: 12,
      );

      expect(endpoint.year, 2026);
      expect(endpoint.month, 12);
      expect(endpoint.familyId!.uuid, '018e0000-0000-7000-8000-000000000001');
      final stat = stats.single;
      expect(stat.foodId, '018e0000-0000-7000-8000-000000000088');
      expect(stat.foodName, 'Sữa tươi');
      expect(stat.closingQuantity, 3);
      expect(stat.entries.single.quantityChange, 4);
    },
  );

  test('monthlyFoodStatFromProtocol keeps the name as key without an id', () {
    final stat = monthlyFoodStatFromProtocol(
      protocol.FridgeFoodMonthlyStat(
        foodItem: protocol.FoodItem(name: 'Cá'),
        unitName: 'kg',
        openingQuantity: 0,
        totalAdded: 0,
        totalConsumed: 0,
        closingQuantity: 0,
        entries: const [],
      ),
    );
    expect(stat.foodId, isEmpty);
    expect(stat.key, 'Cá');
  });

  testWidgets('StatsScreen shows rows from the injected repository', (
    tester,
  ) async {
    final family = FamilySpacesController(repository: MockFamilyRepository());
    final fridge = FridgeController(repository: MockFridgeRepository());
    addTearDown(family.dispose);
    addTearDown(fridge.dispose);
    await tester.runAsync(() async {
      await family.load();
      await fridge.load();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatsScreen(
          familySpacesController: family,
          fridgeController: fridge,
          statsRepository: MockStatsRepository(
            stats: const [
              MonthlyFoodStat(
                foodId: 'f1',
                foodName: 'Sữa tươi',
                unitName: 'hộp',
                openingQuantity: 0,
                totalAdded: 4,
                totalConsumed: 1,
                closingQuantity: 3,
                entries: [],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sữa tươi'), findsOneWidget);
    expect(find.text('Còn 3 hộp'), findsOneWidget);
  });
}
