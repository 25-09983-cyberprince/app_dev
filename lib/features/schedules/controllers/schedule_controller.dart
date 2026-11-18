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
    final isFirst = _all.isEmpty;
    if (isFirst) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final fetched = await _repository.fetchSchedules();
      _error = null;
      if (isFirst || !listEquals(_all, fetched)) {
        _all = fetched;
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (isFirst) _error = e.message;
    } catch (_) {
      if (isFirst) _error = 'Could not load schedules.';
    } finally {
      if (isFirst) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<String?> createSchedule({
    String? facultyId,
    List<String>? facultyIds,
    required String title,
    required String type,
    required String startAt,
    required String endAt,
    required bool allDay,
    required String status,
  }) async {
    try {
      await _repository.createSchedule(
        facultyId: facultyId,
        facultyIds: facultyIds,
        title: title,
        type: type,
        startAt: startAt,
        endAt: endAt,
        allDay: allDay,
        status: status,
      );
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not create schedule.';
    }
  }

  Future<String?> updateSchedule({
    required String id,
    String? facultyId,
    required String title,
    required String type,
    required String startAt,
    required String endAt,
    required bool allDay,
    required String status,
  }) async {
    try {
      await _repository.updateSchedule(
        id: id,
        facultyId: facultyId,
        title: title,
        type: type,
        startAt: startAt,
        endAt: endAt,
        allDay: allDay,
        status: status,
      );
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update schedule.';
    }
  }

  Future<String?> deleteSchedule(String id) async {
    try {
      await _repository.deleteSchedule(id);
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete schedule.';
    }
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
