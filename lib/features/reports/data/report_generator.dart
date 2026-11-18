import '../../activities/models/activity_request.dart';
import '../../auth/models/app_user.dart';
import '../../leaves/models/leave_request.dart';
import '../../schedules/models/faculty_schedule.dart';

class ReportGenerator {
  ReportGenerator._();

  /// Generates CSV data for Schedules.
  /// If [isAdmin] is false, filters data to include only schedules assigned to [user] or all-faculty events.
  static String generateScheduleCsv({
    required List<FacultySchedule> schedules,
    required AppUser? user,
    required bool isAdmin,
  }) {
    final list = isAdmin
        ? schedules
        : schedules.where((s) => s.facultyName == user?.name || s.isAllFaculty).toList();

    final buffer = StringBuffer();
    buffer.writeln('ID,Title,Type,Faculty/Assigned,Start Time,End Time,All Day,Status,Conflict Detected');

    for (final s in list) {
      final title = _escapeCsv(s.title);
      final type = _escapeCsv(s.type.label);
      final faculty = _escapeCsv(s.facultyName);
      final start = _escapeCsv(s.start.toIso8601String());
      final end = _escapeCsv(s.end.toIso8601String());
      final allDay = s.allDay ? 'Yes' : 'No';
      final status = _escapeCsv(s.status);
      final conflict = schedules.any((o) => o.id != s.id && s.overlaps(o)) ? 'YES' : 'NO';

      buffer.writeln('${s.id},$title,$type,$faculty,$start,$end,$allDay,$status,$conflict');
    }

    return buffer.toString();
  }

  /// Generates CSV data for Leaves.
  /// If [isAdmin] is false, filters data to include only leave requests belonging to [user].
  static String generateLeaveCsv({
    required List<LeaveRequest> leaves,
    required AppUser? user,
    required bool isAdmin,
  }) {
    final list = isAdmin
        ? leaves
        : leaves.where((l) => l.facultyName == user?.name).toList();

    final buffer = StringBuffer();
    buffer.writeln('ID,Faculty Name,Reason / Title,Date Range,Status,Substitute Teacher');

    for (final l in list) {
      final faculty = _escapeCsv(l.facultyName);
      final title = _escapeCsv(l.title);
      final dates = _escapeCsv(l.dateLabel);
      final status = _escapeCsv(l.rawStatus);
      final sub = _escapeCsv(l.substituteName ?? 'None Assigned');

      buffer.writeln('${l.id},$faculty,$title,$dates,$status,$sub');
    }

    return buffer.toString();
  }

  /// Generates CSV data for Activity Requests.
  /// If [isAdmin] is false, filters data to include only activities belonging to [user].
  static String generateActivityCsv({
    required List<ActivityRequest> activities,
    required AppUser? user,
    required bool isAdmin,
  }) {
    final list = isAdmin
        ? activities
        : activities.where((a) => a.facultyName == user?.name).toList();

    final buffer = StringBuffer();
    buffer.writeln('ID,Faculty Name,Activity Title,Start At,End At,Status');

    for (final a in list) {
      final faculty = _escapeCsv(a.facultyName);
      final title = _escapeCsv(a.title);
      final start = _escapeCsv(a.startAt);
      final end = _escapeCsv(a.endAt);
      final status = _escapeCsv(a.rawStatus);

      buffer.writeln('${a.id},$faculty,$title,$start,$end,$status');
    }

    return buffer.toString();
  }

  /// Generates a human-readable master report document.
  static String generateSummaryTextReport({
    required List<FacultySchedule> schedules,
    required List<LeaveRequest> leaves,
    required List<ActivityRequest> activities,
    required AppUser? user,
    required bool isAdmin,
  }) {
    final now = DateTime.now();
    final buffer = StringBuffer();
    buffer.writeln('====================================================');
    buffer.writeln('          CANOSSA COLLEGE FACULTY SYNC REPORT       ');
    buffer.writeln('====================================================');
    buffer.writeln('Generated On : ${now.toString().substring(0, 19)}');
    buffer.writeln('User Account : ${user?.name ?? "Unknown"} (${isAdmin ? "Administrator" : "Faculty Client"})');
    buffer.writeln('Scope        : ${isAdmin ? "System Master Export (All Records)" : "Personal Faculty Export"}');
    buffer.writeln('====================================================\n');

    final userSchedules = isAdmin
        ? schedules
        : schedules.where((s) => s.facultyName == user?.name || s.isAllFaculty).toList();
    final userLeaves = isAdmin
        ? leaves
        : leaves.where((l) => l.facultyName == user?.name).toList();
    final userActivities = isAdmin
        ? activities
        : activities.where((a) => a.facultyName == user?.name).toList();

    buffer.writeln('1. SCHEDULE SUMMARY');
    buffer.writeln('   Total Schedules      : ${userSchedules.length}');
    buffer.writeln('   Schedule Conflicts   : ${userSchedules.where((s) => schedules.any((o) => o.id != s.id && s.overlaps(o))).length}');
    buffer.writeln('');

    buffer.writeln('2. LEAVE TRACKER SUMMARY');
    buffer.writeln('   Total Requests       : ${userLeaves.length}');
    buffer.writeln('   Approved Leaves      : ${userLeaves.where((l) => l.isApproved).length}');
    buffer.writeln('   Pending Requests     : ${userLeaves.where((l) => l.isPending).length}');
    buffer.writeln('   Substitutes Assigned : ${userLeaves.where((l) => l.hasSubstitute).length}');
    buffer.writeln('');

    buffer.writeln('3. ACTIVITY REQUESTS SUMMARY');
    buffer.writeln('   Total Activities     : ${userActivities.length}');
    buffer.writeln('   Approved Activities  : ${userActivities.where((a) => a.isApproved).length}');
    buffer.writeln('   Pending Activities   : ${userActivities.where((a) => a.isPending).length}');
    buffer.writeln('====================================================');

    return buffer.toString();
  }

  static String _escapeCsv(String text) {
    if (text.contains(',') || text.contains('"') || text.contains('\n')) {
      final escaped = text.replaceAll('"', '""');
      return '"$escaped"';
    }
    return text;
  }
}
