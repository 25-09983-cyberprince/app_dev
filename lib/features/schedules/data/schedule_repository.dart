import '../../../core/network/api_client.dart';
import '../models/faculty_schedule.dart';

abstract class ScheduleRepository {
  Future<List<FacultySchedule>> fetchSchedules();
}

/// Loads schedules from the backend (GET /schedules).
class ApiScheduleRepository implements ScheduleRepository {
  ApiScheduleRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<FacultySchedule>> fetchSchedules() async {
    final data = await _api.get('/schedules') as List<dynamic>;
    return data
        .map((e) => FacultySchedule.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
