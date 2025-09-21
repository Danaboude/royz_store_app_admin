part of 'vendors_cubit.dart';

abstract class VendorsState {}
class VendorsInitial extends VendorsState {}
class VendorsLoading extends VendorsState {}
class VendorsLoaded extends VendorsState {
  final List<Vendor> vendors;
  VendorsLoaded(this.vendors);
}
class VendorsError extends VendorsState {
  final String message;
  VendorsError(this.message);
}

class VendorsAnalyticsLoading extends VendorsState {}
class VendorsAnalyticsLoaded extends VendorsState {
  final Map<String, dynamic> analytics;
  VendorsAnalyticsLoaded(this.analytics);
}
class VendorsAnalyticsError extends VendorsState {
  final String message;
  VendorsAnalyticsError(this.message);
}

class VendorsMonitoringLoading extends VendorsState {}
class VendorsMonitoringLoaded extends VendorsState {
  final Map<String, dynamic> monitoring;
  VendorsMonitoringLoaded(this.monitoring);
}
class VendorsMonitoringError extends VendorsState {
  final String message;
  VendorsMonitoringError(this.message);
}

class VendorsNotificationsLoading extends VendorsState {}
class VendorsNotificationsLoaded extends VendorsState {
  final List<dynamic> notifications;
  VendorsNotificationsLoaded(this.notifications);
}
class VendorsNotificationsError extends VendorsState {
  final String message;
  VendorsNotificationsError(this.message);
} 