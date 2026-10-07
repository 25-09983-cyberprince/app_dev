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
  String? _error;

  List<LeaveRequest> get leaves => List.unmodifiable(_leaves);
  List<FacultyOption> get faculty => List.unmodifiable(_faculty);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get substitutesAssigned => _leaves.where((l) => l.hasSubstitute).length;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _leaves = await _repository.fetchLeaves();
      _faculty = await _repository.fetchFaculty();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load leave requests.';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Returns null on success, or an error message to show the user.
  Future<String?> assignSubstitute(LeaveRequest leave, FacultyOption substitute) async {
    try {
      await _repository.assignSubstitute(leave.id, substitute.id);
      _leaves = await _repository.fetchLeaves();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not assign the substitute.';
    }
  }

  void clear() {
    _leaves = [];
    _faculty = [];
    _error = null;
    notifyListeners();
  }
}
