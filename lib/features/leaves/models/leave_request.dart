import '../../../core/utils/time_utils.dart';

/// A faculty member who can be picked as a substitute.
class FacultyOption {
  const FacultyOption({required this.id, required this.name});

  final String id;
  final String name;

  factory FacultyOption.fromJson(Map<String, dynamic> json) =>
      FacultyOption(id: json['id'].toString(), name: json['name'] as String);
}

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.facultyName,
    required this.title,
    required this.dateLabel,
    required this.rawStatus,
    this.substituteName,
  });

  final String id;
  final String facultyName;
  final String title;
  final String dateLabel;
  final String rawStatus; // 'Pending', 'Approved', 'Rejected'
  final String? substituteName;

  bool get hasSubstitute => substituteName != null;
  bool get isPending => rawStatus == 'Pending';
  bool get isApproved => rawStatus == 'Approved';
  bool get isRejected => rawStatus == 'Rejected';

  String get statusLabel {
    if (isApproved) {
      return hasSubstitute ? 'Approved (Covered by $substituteName)' : 'Approved (Pending Sub)';
    }
    return rawStatus;
  }

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['start_date'] as String);
    final end = DateTime.parse(json['end_date'] as String);
    return LeaveRequest(
      id: json['id'].toString(),
      facultyName: json['faculty_name'] as String,
      title: json['title'] as String,
      rawStatus: json['status'] as String? ?? 'Pending',
      dateLabel: start == end
          ? '${formatDate(start)} (Full Day)'
          : '${formatDate(start)} – ${formatDate(end)}',
      substituteName: json['substitute_name'] as String?,
    );
  }
}
