import '../../../core/network/api_client.dart';
import '../models/faculty_schedule.dart';

abstract class ScheduleRepository {
  Future<List<FacultySchedule>> fetchSchedules();
  Future<void> createSchedule({
    String? facultyId,
    List<String>? facultyIds,
    required String title,
    required String type,
    required String startAt,
    required String endAt,
    required bool allDay,
    required String status,
  });
  Future<void> updateSchedule({
    required String id,
    String? facultyId,
    required String title,
    required String type,
    required String startAt,
    required String endAt,
    required bool allDay,
    required String status,
  });
  Future<void> deleteSchedule(String id);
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

  @override
  Future<void> createSchedule({
    String? facultyId,
    List<String>? facultyIds,
    required String title,
    required String type,
    required String startAt,
    required String endAt,
    required bool allDay,
    required String status,
  }) async {
    await _api.post('/schedules', {
      if (facultyIds != null && facultyIds.isNotEmpty)
        'faculty_ids': facultyIds.map((id) => int.parse(id)).toList()
      else if (facultyId != null && facultyId.isNotEmpty)
        'faculty_id': int.parse(facultyId),
      'title': title,
      'type': type,
      'start_at': startAt,
      'end_at': endAt,
      'all_day': allDay,
      'status': status,
    });
  }

  @override
  Future<void> updateSchedule({
    required String id,
    String? facultyId,
    required String title,
    required String type,
    required String startAt,
    required String endAt,
    required bool allDay,
    required String status,
  }) async {
    await _api.put('/schedules/$id', {
      if (facultyId != null && facultyId.isNotEmpty) 'faculty_id': int.parse(facultyId) else 'faculty_id': null,
      'title': title,
      'type': type,
      'start_at': startAt,
      'end_at': endAt,
      'all_day': allDay,
      'status': status,
    });
  }

  @override
  Future<void> deleteSchedule(String id) async {
    await _api.delete('/schedules/$id');
  }
}
