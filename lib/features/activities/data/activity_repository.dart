import '../../../core/network/api_client.dart';
import '../models/activity_request.dart';

abstract class ActivityRepository {
  Future<List<ActivityRequest>> fetchActivities();
  Future<void> createActivity(String title, String startAt, String endAt);
  Future<void> approveActivity(String id);
  Future<void> rejectActivity(String id);
  Future<void> deleteActivity(String id);
}

class ApiActivityRepository implements ActivityRepository {
  ApiActivityRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ActivityRequest>> fetchActivities() async {
    final data = await _api.get('/activity-requests') as List<dynamic>;
    return data.map((e) => ActivityRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> createActivity(String title, String startAt, String endAt) async {
    await _api.post('/activity-requests', {
      'title': title,
      'start_at': startAt,
      'end_at': endAt,
    });
  }

  @override
  Future<void> approveActivity(String id) async {
    await _api.post('/activity-requests/$id/approve', {});
  }

  @override
  Future<void> rejectActivity(String id) async {
    await _api.post('/activity-requests/$id/reject', {});
  }

  @override
  Future<void> deleteActivity(String id) async {
    await _api.delete('/activity-requests/$id');
  }
}
