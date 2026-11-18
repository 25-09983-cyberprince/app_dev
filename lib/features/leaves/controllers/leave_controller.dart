import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/leave_repository.dart';
import '../models/leave_request.dart';

class LeaveController extends ChangeNotifier {
  LeaveController(this._repository);

  final LeaveRepository _repository;

  List<LeaveRequest> _leaves = [];
  List<FacultyOption> _faculty = [];
  bool _isLoading = false;
  bool _hasInitialLoaded = false;
  String? _error;

  List<LeaveRequest> get leaves => List.unmodifiable(_leaves);
  List<FacultyOption> get faculty => List.unmodifiable(_faculty);
  bool get isLoading => _isLoading && !_hasInitialLoaded;
  bool get hasInitialLoaded => _hasInitialLoaded;
  String? get error => _error;
  int get substitutesAssigned => _leaves.where((l) => l.hasSubstitute).length;

  Future<void> load({bool silent = false}) async {
    final showLoading = !_hasInitialLoaded && !silent;
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final fetchedLeaves = await _repository.fetchLeaves();
      final fetchedFaculty = await _repository.fetchFaculty();
      _error = null;
      _hasInitialLoaded = true;
      if (!listEquals(_leaves, fetchedLeaves) || !listEquals(_faculty, fetchedFaculty)) {
        _leaves = fetchedLeaves;
        _faculty = fetchedFaculty;
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (!_hasInitialLoaded) _error = e.message;
    } catch (_) {
      if (!_hasInitialLoaded) _error = 'Could not load leave requests.';
    } finally {
      if (showLoading) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Returns null on success, or an error message to show the user.
  Future<String?> assignSubstitute(LeaveRequest leave, FacultyOption substitute) async {
    try {
      await _repository.assignSubstitute(leave.id, substitute.id);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not assign the substitute.';
    }
  }

  Future<String?> applyLeave(String title, String startDate, String endDate) async {
    try {
      await _repository.applyLeave(title, startDate, endDate);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not submit leave application.';
    }
  }

  Future<String?> approveLeave(LeaveRequest leave) async {
    try {
      await _repository.approveLeave(leave.id);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not approve leave.';
    }
  }

  Future<String?> rejectLeave(LeaveRequest leave) async {
    try {
      await _repository.rejectLeave(leave.id);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not reject leave.';
    }
  }

  Future<String?> deleteLeave(String leaveId) async {
    try {
      await _repository.deleteLeave(leaveId);
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete leave request.';
    }
  }

  void clear() {
    _leaves = [];
    _faculty = [];
    _error = null;
    _hasInitialLoaded = false;
    _isLoading = false;
    notifyListeners();
  }
}
