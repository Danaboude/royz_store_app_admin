class NotificationStats {
  final int totalNotifications;
  final int unreadNotifications;
  final List<NotificationTypeCount> notificationsByType;
  final int recentNotifications;
  final int activeTokens;

  NotificationStats({
    required this.totalNotifications,
    required this.unreadNotifications,
    required this.notificationsByType,
    required this.recentNotifications,
    required this.activeTokens,
  });

  factory NotificationStats.fromJson(Map<String, dynamic> json) {
    return NotificationStats(
      totalNotifications: json['totalNotifications'] ?? 0,
      unreadNotifications: json['unreadNotifications'] ?? 0,
      notificationsByType: (json['notificationsByType'] as List<dynamic>?)
              ?.map((e) => NotificationTypeCount.fromJson(e))
              .toList() ??
          [],
      recentNotifications: json['recentNotifications'] ?? 0,
      activeTokens: json['activeTokens'] ?? 0,
    );
  }
}

class NotificationTypeCount {
  final String type;
  final int count;

  NotificationTypeCount({
    required this.type,
    required this.count,
  });

  factory NotificationTypeCount.fromJson(Map<String, dynamic> json) {
    return NotificationTypeCount(
      type: json['type'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class FCMTokenStats {
  final List<DeviceTokenCount> tokensByDevice;
  final List<RoleTokenCount> tokensByRole;

  FCMTokenStats({
    required this.tokensByDevice,
    required this.tokensByRole,
  });

  factory FCMTokenStats.fromJson(Map<String, dynamic> json) {
    return FCMTokenStats(
      tokensByDevice: (json['tokensByDevice'] as List<dynamic>?)
              ?.map((e) => DeviceTokenCount.fromJson(e))
              .toList() ??
          [],
      tokensByRole: (json['tokensByRole'] as List<dynamic>?)
              ?.map((e) => RoleTokenCount.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class DeviceTokenCount {
  final String deviceType;
  final int count;

  DeviceTokenCount({
    required this.deviceType,
    required this.count,
  });

  factory DeviceTokenCount.fromJson(Map<String, dynamic> json) {
    return DeviceTokenCount(
      deviceType: json['device_type'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class RoleTokenCount {
  final int roleId;
  final int count;

  RoleTokenCount({
    required this.roleId,
    required this.count,
  });

  factory RoleTokenCount.fromJson(Map<String, dynamic> json) {
    return RoleTokenCount(
      roleId: json['role_id'] ?? 0,
      count: json['count'] ?? 0,
    );
  }
}

class SendNotificationPayload {
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;

  SendNotificationPayload({
    required this.title,
    required this.body,
    required this.type,
    this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'data': {
        'type': type,
        ...?data,
      },
    };
  }
}

class SendToUserPayload extends SendNotificationPayload {
  final int userId;

  SendToUserPayload({
    required super.title,
    required super.body,
    required super.type,
    required this.userId,
    super.data,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'userId': userId,
    };
  }
}

class SendToRolePayload extends SendNotificationPayload {
  final int roleId;

  SendToRolePayload({
    required super.title,
    required super.body,
    required super.type,
    required this.roleId,
    super.data,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'roleId': roleId,
    };
  }
} 