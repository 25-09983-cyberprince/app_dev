import '../../../core/constants/app_strings.dart';
import '../../../core/utils/time_utils.dart';

enum ScheduleType {
  classSession('Class'),
  meeting('Meeting'),
  leave('Leave'),
  seminar('Seminar'),
  activity('Activity');

  const ScheduleType(this.label);
  final String label;
}

class FacultySchedule {
  const FacultySchedule({
    required this.id,
    required this.title,
    required this.type,
    required this.facultyName,
    required this.start,
    required this.end,
    this.allDay = false,
    this.status = 'Active',
  });

  final String id;
  final String title;
  final ScheduleType type;
  final String facultyName;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final String status;

  /// Builds an entry from the backend's JSON. A null faculty_name means
  /// the entry applies to everyone ("All Faculty").
  factory FacultySchedule.fromJson(Map<String, dynamic> json) => FacultySchedule(
        id: json['id'].toString(),
        title: json['title'] as String,
        type: ScheduleType.values.byName(json['type'] as String),
        facultyName: json['faculty_name'] as String? ?? AppStrings.allFaculty,
        start: DateTime.parse(json['start_at'] as String).toLocal(),
        end: DateTime.parse(json['end_at'] as String).toLocal(),
        allDay: json['all_day'] as bool? ?? false,
        status: json['status'] as String? ?? 'Active',
      );

  bool get isAllFaculty => facultyName == AppStrings.allFaculty;

  /// True when both entries involve the same person (or "All Faculty")
  /// and their time ranges overlap.
  bool overlaps(FacultySchedule other) {
    final sameFaculty =
        facultyName == other.facultyName || isAllFaculty || other.isAllFaculty;
    return sameFaculty && rangesOverlap(start, end, other.start, other.end);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FacultySchedule &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          type == other.type &&
          facultyName == other.facultyName &&
          start == other.start &&
          end == other.end &&
          allDay == other.allDay &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, title, type, facultyName, start, end, allDay, status);
}
