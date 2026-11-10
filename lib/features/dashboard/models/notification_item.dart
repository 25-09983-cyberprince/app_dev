class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final bool read;
  final String createdAt;

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'].toString(),
        title: json['title'] as String,
        message: json['message'] as String,
        read: json['read'] as bool? ?? false,
        createdAt: json['created_at'] as String? ?? '',
      );
}
