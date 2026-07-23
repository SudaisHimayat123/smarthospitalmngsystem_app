/// Notification Model
/// Represents an in-app notification for the hospital system.
library;

enum NotificationType {
  appointment,
  prescription,
  report,
  reminder,
  general,
  billing,
  system,
  promo,
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? actionRoute;    // Named route to navigate to on tap
  final String? actionId;       // ID of the related entity
  final String? iconPath;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.actionRoute,
    this.actionId,
    this.iconPath,
  });

  /// Returns type as display string
  String get typeDisplay {
    switch (type) {
      case NotificationType.appointment:
        return 'Appointment';
      case NotificationType.prescription:
        return 'Prescription';
      case NotificationType.report:
        return 'Report';
      case NotificationType.reminder:
        return 'Reminder';
      case NotificationType.general:
        return 'General';
      case NotificationType.billing:
        return 'Billing';
      case NotificationType.system:
        return 'System';
      case NotificationType.promo:
        return 'Promo';
    }
  }

  /// Returns time ago string (e.g., "2 hours ago", "Yesterday")
  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return '${(diff.inDays / 30).floor()}mo ago';
  }

  String get message => body;
  String get formattedTime => timeAgo;

  /// Creates a copy marked as read
  NotificationModel markAsRead() => NotificationModel(
        id: id,
        title: title,
        body: body,
        type: type,
        isRead: true,
        createdAt: createdAt,
        actionRoute: actionRoute,
        actionId: actionId,
        iconPath: iconPath,
      );

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
    String? actionRoute,
    String? actionId,
    String? iconPath,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      actionRoute: actionRoute ?? this.actionRoute,
      actionId: actionId ?? this.actionId,
      iconPath: iconPath ?? this.iconPath,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
        'actionRoute': actionRoute,
        'actionId': actionId,
        'iconPath': iconPath,
      };

  factory NotificationModel.fromMap(Map<String, dynamic> map) =>
      NotificationModel(
        id: map['id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        type: NotificationType.values.firstWhere(
          (t) => t.name == map['type'],
          orElse: () => NotificationType.general,
        ),
        isRead: map['isRead'] as bool? ?? false,
        createdAt: DateTime.parse(map['createdAt'] as String),
        actionRoute: map['actionRoute'] as String?,
        actionId: map['actionId'] as String?,
        iconPath: map['iconPath'] as String?,
      );
}
