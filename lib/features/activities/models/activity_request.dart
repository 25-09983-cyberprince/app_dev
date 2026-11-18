class ActivityRequest {
  const ActivityRequest({
    required this.id,
    required this.facultyName,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.rawStatus,
  });

  final String id;
  final String facultyName;
  final String title;
  final String startAt;
  final String endAt;
  final String rawStatus; // 'Pending', 'Approved', 'Rejected'

  bool get isPending => rawStatus == 'Pending';
  bool get isApproved => rawStatus == 'Approved';
  bool get isRejected => rawStatus == 'Rejected';

  factory ActivityRequest.fromJson(Map<String, dynamic> json) => ActivityRequest(
        id: json['id'].toString(),
        facultyName: json['faculty_name'] as String,
        title: json['title'] as String,
        startAt: json['start_at'] as String? ?? '',
        endAt: json['end_at'] as String? ?? '',
        rawStatus: json['status'] as String? ?? 'Pending',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityRequest &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          facultyName == other.facultyName &&
          title == other.title &&
          startAt == other.startAt &&
          endAt == other.endAt &&
          rawStatus == other.rawStatus;

  @override
  int get hashCode => Object.hash(id, facultyName, title, startAt, endAt, rawStatus);
}
