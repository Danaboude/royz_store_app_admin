import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/vendor.dart';
import '../services/admin_service.dart';

part 'vendors_state.dart';

class VendorsCubit extends Cubit<VendorsState> {
  VendorsCubit() : super(VendorsInitial());

  Future<void> loadVendors() async {
    emit(VendorsLoading());
    try {
      final data = await AdminService.getAdminUsers();
      final vendors = (data['users'] as List)
        .map((e) => Vendor.fromJson(e))
        .toList();
      emit(VendorsLoaded(vendors));
    } catch (e) {
      emit(VendorsError(e.toString()));
    }
  }

  Future<void> loadVendorAnalytics({int? vendorId, String? startDate, String? endDate}) async {
    emit(VendorsAnalyticsLoading());
    try {
      final analytics = await AdminService.getVendorAnalytics();
      emit(VendorsAnalyticsLoaded(analytics));
    } catch (e) {
      emit(VendorsAnalyticsError(e.toString()));
    }
  }

  Future<void> loadVendorMonitoring({int page = 1, int limit = 20, String search = ''}) async {
    emit(VendorsMonitoringLoading());
    try {
      final monitoring = await AdminService.getVendorMonitoringStats(page: page, limit: limit, search: search);
      emit(VendorsMonitoringLoaded(monitoring));
    } catch (e) {
      emit(VendorsMonitoringError(e.toString()));
    }
  }

  Future<void> loadVendorNotifications() async {
    emit(VendorsNotificationsLoading());
    try {
      final notifications = await AdminService.getVendorNotifications();
      emit(VendorsNotificationsLoaded(notifications));
    } catch (e) {
      emit(VendorsNotificationsError(e.toString()));
    }
  }
} 