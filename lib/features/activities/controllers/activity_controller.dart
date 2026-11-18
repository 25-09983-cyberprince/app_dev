import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/activity_repository.dart';
import '../models/activity_request.dart';

class ActivityController extends ChangeNotifier {
  ActivityController(this._repository);

  final ActivityRepository _repository;

  List<ActivityRequest> _activities = [];
  bool _isLoading = false;
  bool _hasInitialLoaded = false;
  String? _error;

  List<ActivityRequest> get activities => List.unmodifiable(_activities);
  bool get isLoading => _isLoading && !_hasInitialLoaded;
  bool get hasInitialLoaded => _hasInitialLoaded;
  String? get error => _error;

  Future<void> load({bool silent = false}) async {
    final showLoading = !_hasInitialLoaded && !silent;
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final fetched = await _repository.fetchActivities();
      _error = null;
      _hasInitialLoaded = true;
      if (!listEquals(_activities, fetched)) {
        _activities = fetched;
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (!_hasInitialLoaded) _error = e.message;
    } catch (_) {
      if (!_hasInitialLoaded) _error = 'Could not load activities.';
    } finally {
      if (showLoading) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<String?> createActivity(String title, String startAt, String endAt) async {
    try {
      await _repository.createActivity(title, startAt, endAt);
      await load(silent: true);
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
      await load(silent: true);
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
      await load(silent: true);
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
      await load(silent: true);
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
    _hasInitialLoaded = false;
    _isLoading = false;
    notifyListeners();
  }
}
