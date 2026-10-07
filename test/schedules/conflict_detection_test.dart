import 'package:app_dev_project/features/schedules/controllers/schedule_controller.dart';
import 'package:app_dev_project/features/schedules/data/schedule_repository.dart';
import 'package:app_dev_project/features/schedules/models/faculty_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

FacultySchedule entry(String id, String faculty, int startHour, int endHour) =>
    FacultySchedule(
      id: id,
      title: id,
      type: ScheduleType.meeting,
      facultyName: faculty,
      start: DateTime(2026, 1, 5, startHour),
      end: DateTime(2026, 1, 5, endHour),
    );

class FakeRepository extends ScheduleRepository {
  FakeRepository(this.data);
  final List<FacultySchedule> data;

  @override
  Future<List<FacultySchedule>> fetchSchedules() async => data;
}

void main() {
  test('overlapping entries for the same faculty conflict', () {
    expect(entry('a', 'Mrs. Santos', 9, 11).overlaps(entry('b', 'Mrs. Santos', 10, 12)), isTrue);
  });

  test('back-to-back entries do not conflict', () {
    expect(entry('a', 'Mrs. Santos', 9, 10).overlaps(entry('b', 'Mrs. Santos', 10, 11)), isFalse);
  });

  test('different faculty do not conflict', () {
    expect(entry('a', 'Mrs. Santos', 9, 11).overlaps(entry('b', 'Mr. Cruz', 9, 11)), isFalse);
  });

  test('All Faculty events conflict with anyone during that time', () {
    expect(entry('a', 'All Faculty', 9, 11).overlaps(entry('b', 'Mr. Cruz', 10, 12)), isTrue);
  });

  test('controller counts every entry involved in a conflict', () async {
    final controller = ScheduleController(FakeRepository([
      entry('a', 'Mrs. Santos', 9, 11),
      entry('b', 'Mrs. Santos', 10, 12),
      entry('c', 'Mr. Cruz', 9, 10),
    ]));
    await controller.load();
    expect(controller.conflictCount, 2);
  });

  test('search filters the list but not the conflict count', () async {
    final controller = ScheduleController(FakeRepository([
      entry('a', 'Mrs. Santos', 9, 11),
      entry('b', 'Mrs. Santos', 10, 12),
    ]));
    await controller.load();
    controller.setQuery('zzz');
    expect(controller.filtered, isEmpty);
    expect(controller.conflictCount, 2);
  });
}
