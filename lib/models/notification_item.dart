/// Model notifikasi pengguna dari API / lokal.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime? readAt;
  final DateTime? createdAt;

  bool get isRead => readAt != null;

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final readRaw = json['read_at'];
    final createdRaw = json['created_at'];
    return NotificationItem(
      id: '${json['id'] ?? ''}',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      readAt: readRaw == null ? null : DateTime.tryParse('$readRaw'),
      createdAt: createdRaw == null ? null : DateTime.tryParse('$createdRaw'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'read_at': readAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
      };

  NotificationItem copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? readAt,
    DateTime? createdAt,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
