import '../domain/home_summary.dart';

abstract interface class HomeRepository {
  Future<HomeSummary> loadSummary(DateTime date);
}
