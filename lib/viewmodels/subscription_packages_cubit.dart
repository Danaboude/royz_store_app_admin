import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/subscription_package.dart';
import '../services/subscription_packages_service.dart';

part 'subscription_packages_state.dart';

class SubscriptionPackagesCubit extends Cubit<SubscriptionPackagesState> {
  SubscriptionPackagesCubit() : super(SubscriptionPackagesInitial());

  Future<List<SubscriptionPackage>> loadSubscriptionPackages() async {
    emit(SubscriptionPackagesLoading());
    try {
      final packages = await SubscriptionPackagesService.getSubscriptionPackages();
      emit(SubscriptionPackagesLoaded(packages));
      return packages;
    } catch (e) {
      emit(SubscriptionPackagesError(e.toString()));
    }
    return [];
  }

  Future<void> addSubscriptionPackage(Map<String, dynamic> pkg) async {
    try {
      await SubscriptionPackagesService.createSubscriptionPackage(pkg);
      await loadSubscriptionPackages();
    } catch (e) {
      emit(SubscriptionPackagesError(e.toString()));
    }
  }

  Future<void> updateSubscriptionPackage(int id, Map<String, dynamic> pkg) async {
    try {
      await SubscriptionPackagesService.updateSubscriptionPackage(id, pkg);
      await loadSubscriptionPackages();
    } catch (e) {
      emit(SubscriptionPackagesError(e.toString()));
    }
  }

  Future<void> deleteSubscriptionPackage(int id) async {
    try {
      await SubscriptionPackagesService.deleteSubscriptionPackage(id);
      await loadSubscriptionPackages();
    } catch (e) {
      emit(SubscriptionPackagesError(e.toString()));
    }
  }

  Future<List<Map<String, dynamic>>> getVendorTypes() async {
    try {
      return await SubscriptionPackagesService.getVendorTypes();
    } catch (e) {
      emit(SubscriptionPackagesError(e.toString()));
      return [];
    }
  }
} 