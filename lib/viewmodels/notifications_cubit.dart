import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/notification.dart';
import '../services/admin_service.dart';

// Events
abstract class NotificationsEvent {}

class LoadNotificationStats extends NotificationsEvent {}

class LoadFCMTokenStats extends NotificationsEvent {}

class SendNotification extends NotificationsEvent {
  final SendNotificationPayload payload;
  final String targetType;
  final int? userId;
  final int? roleId;

  SendNotification({
    required this.payload,
    required this.targetType,
    this.userId,
    this.roleId,
  });
}

// States
abstract class NotificationsState {}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsStatsLoaded extends NotificationsState {
  final NotificationStats stats;
  final FCMTokenStats? fcmStats;

  NotificationsStatsLoaded({
    required this.stats,
    this.fcmStats,
  });
}

class NotificationsError extends NotificationsState {
  final String message;

  NotificationsError(this.message);
}

class NotificationSent extends NotificationsState {
  final String message;

  NotificationSent(this.message);
}

class SendingNotification extends NotificationsState {}

// Cubit
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(NotificationsInitial());

  Future<void> loadStats() async {
    emit(NotificationsLoading());
    try {
      final statsData = await AdminService.getNotificationStats();
      final fcmStatsData = await AdminService.getFCMTokenStats();
      
      final stats = NotificationStats.fromJson(statsData);
      final fcmStats = FCMTokenStats.fromJson(fcmStatsData);
      
      emit(NotificationsStatsLoaded(stats: stats, fcmStats: fcmStats));
    } catch (e) {
      emit(NotificationsError(e.toString()));
    }
  }

  Future<void> sendNotification({
    required String title,
    required String body,
    required String type,
    required String targetType,
    int? userId,
    int? roleId,
    Map<String, dynamic>? data,
  }) async {
    emit(SendingNotification());
    
    try {
      final payload = SendNotificationPayload(
        title: title,
        body: body,
        type: type,
        data: data,
      );

      Map<String, dynamic> result;
      
      switch (targetType) {
        case 'user':
          if (userId == null) {
            emit(NotificationsError('User ID is required'));
            return;
          }
          final userPayload = SendToUserPayload(
            title: title,
            body: body,
            type: type,
            userId: userId,
            data: data,
          );
          result = await AdminService.sendNotificationToUser(userPayload.toJson());
          break;
          
        case 'role':
          if (roleId == null) {
            emit(NotificationsError('Role ID is required'));
            return;
          }
          final rolePayload = SendToRolePayload(
            title: title,
            body: body,
            type: type,
            roleId: roleId,
            data: data,
          );
          result = await AdminService.sendNotificationToRole(rolePayload.toJson());
          break;
          
        case 'vendors':
          result = await AdminService.sendNotificationToVendors(payload.toJson());
          break;
          
        case 'customers':
          result = await AdminService.sendNotificationToCustomers(payload.toJson());
          break;
          
        case 'all':
          result = await AdminService.sendNotificationToAllUsers(payload.toJson());
          break;
          
        default:
          emit(NotificationsError('Invalid target type'));
          return;
      }

      if (result['success'] == true) {
        emit(NotificationSent(result['message'] ?? 'Notification sent successfully'));
        // Reload stats after sending
        await loadStats();
      } else {
        emit(NotificationsError(result['message'] ?? 'Failed to send notification'));
      }
    } catch (e) {
      emit(NotificationsError(e.toString()));
    }
  }
} 