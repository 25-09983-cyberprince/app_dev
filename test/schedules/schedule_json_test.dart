import 'package:app_dev_project/features/leaves/models/leave_request.dart';
import 'package:app_dev_project/features/schedules/models/faculty_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('null faculty_name means All Faculty', () {
    final s = FacultySchedule.fromJson({
      'id': 1,
      'title': 'Assembly',
      'type': 'activity',
      'faculty_name': null,
      'start_at': '2026-10-07T08:15:00.000Z',
      'end_at': '2026-10-07T09:15:00.000Z',
      'all_day': false,
      'status': 'Active',
    });
    expect(s.isAllFaculty, isTrue);
    expect(s.type, ScheduleType.activity);
    expect(s.end.isAfter(s.start), isTrue);
  });

  test('LeaveRequest.fromJson builds a date label and status', () {
    final leave = LeaveRequest.fromJson({
      'id': 3,
      'title': 'Leave',
      'faculty_name': 'Mr. Cruz',
      'start_date': '2026-10-07',
      'end_date': '2026-10-09',
      'substitute_name': null,
    });
    expect(leave.dateLabel, 'Oct 7, 2026 – Oct 9, 2026');
    expect(leave.status, 'Pending Substitute');
    expect(leave.hasSubstitute, isFalse);
  });
}
