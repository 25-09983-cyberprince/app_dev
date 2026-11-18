import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/activity_repository.dart';
import '../models/activity_request.dart';

class ActivityController extends ChangeNotifier {
  ActivityController(this._repository);

  final ActivityRepository _repository;

  List<ActivityRequest> _activities = [];
  bool _isLoading = false;
  String? _error;

  List<ActivityRequest> get activities => List.unmodifiable(_activities);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    final isFirst = _activities.isEmpty;
    if (isFirst) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final fetched = await _repository.fetchActivities();
      _error = null;
      if (isFirst || !listEquals(_activities, fetched)) {
        _activities = fetched;
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (isFirst) _error = e.message;
    } catch (_) {
      if (isFirst) _error = 'Could not load activities.';
    } finally {
      if (isFirst) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<String?> createActivity(String title, String startAt, String endAt) async {
    try {
      await _repository.createActivity(title, startAt, endAt);
      _activities = await _repository.fetchActivities();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not submit activity request.';
    }
  }

  Future<String?> approveActivity(ActivityRequest act) async {
    try {
      await _repository.approveActivity(act.id);
      _activities = await _repository.fetchActivities();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not approve activity.';
    }
  }

  Future<String?> rejectActivity(ActivityRequest act) async {
    try {
      await _repository.rejectActivity(act.id);
      _activities = await _repository.fetchActivities();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not reject activity.';
    }
  }

  Future<String?> deleteActivity(String id) async {
    try {
      await _repository.deleteActivity(id);
      _activities = await _repository.fetchActivities();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete activity.';
    }
  }

  void clear() {
    _activities = [];
    _error = null;
    notifyListeners();
  }
}
