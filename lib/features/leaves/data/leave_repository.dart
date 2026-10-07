import '../../../core/network/api_client.dart';
import '../models/leave_request.dart';

abstract class LeaveRepository {
  Future<List<LeaveRequest>> fetchLeaves();
  Future<List<FacultyOption>> fetchFaculty();
  Future<void> assignSubstitute(String leaveId, String substituteId);
}

class ApiLeaveRepository implements LeaveRepository {
  ApiLeaveRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<LeaveRequest>> fetchLeaves() async {
    final data = await _api.get('/leaves') as List<dynamic>;
    return data.map((e) => LeaveRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<FacultyOption>> fetchFaculty() async {
    final data = await _api.get('/faculty') as List<dynamic>;
    return data.map((e) => FacultyOption.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> assignSubstitute(String leaveId, String substituteId) async {
    await _api.post('/leaves/$leaveId/substitute', {'substitute_id': int.parse(substituteId)});
  }
}
