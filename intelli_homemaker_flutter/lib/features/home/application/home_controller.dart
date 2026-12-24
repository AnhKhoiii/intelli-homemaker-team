import 'package:flutter/foundation.dart';
import '../../../shared/utils/vietnam_date.dart';
import '../data/home_repository.dart';
import '../domain/home_summary.dart';

class HomeController extends ChangeNotifier {
  HomeController({required this.repository, this.clock = DateTime.now})
    : _selectedDate = vietnamToday(now: clock());

  final HomeRepository repository;
  final DateTime Function() clock;

  bool _isLoading = false;
  String? _errorMessage;
  HomeSummary? _summary;
  DateTime _selectedDate;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  HomeSummary? get summary => _summary;
  DateTime get selectedDate => _selectedDate;

  Future<void> load([DateTime? date]) async {
    _isLoading = true;
    _errorMessage = null;
    if (date != null) {
      _selectedDate = date;
    }
    notifyListeners();

    try {
      _summary = await repository.loadSummary(_selectedDate);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Không thể tải tổng quan trang chủ: $e';
      _summary = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load(_selectedDate);
}
