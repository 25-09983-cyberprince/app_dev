import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/schedule_repository.dart';
import '../models/faculty_schedule.dart';

class ScheduleController extends ChangeNotifier {
  ScheduleController(this._repository);

  final ScheduleRepository _repository;

  List<FacultySchedule> _all = [];
  String _query = '';
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<FacultySchedule> get all => List.unmodifiable(_all);

  /// Entries matching the search text (title, faculty or type).
  List<FacultySchedule> get filtered {
    if (_query.isEmpty) return all;
    return _all
        .where((s) =>
            s.title.toLowerCase().contains(_query) ||
            s.facultyName.toLowerCase().contains(_query) ||
            s.type.label.toLowerCase().contains(_query))
        .toList();
  }

  /// Counts every entry involved in a conflict, ignoring the search filter.
  int get conflictCount => _all.where(hasConflict).length;

  bool hasConflict(FacultySchedule s) =>
      _all.any((other) => other.id != s.id && s.overlaps(other));

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _repository.fetchSchedules();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load schedules.';
    }
    _isLoading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value.trim().toLowerCase();
    notifyListeners();
  }

  /// Wipes loaded data (used on sign-out so the next user never sees it).
  void clear() {
    _all = [];
    _query = '';
    _error = null;
    notifyListeners();
  }
}
