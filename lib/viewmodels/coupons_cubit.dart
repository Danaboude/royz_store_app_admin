import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/coupon.dart';
import '../services/admin_service.dart';

part 'coupons_state.dart';

class CouponsCubit extends Cubit<CouponsState> {
  CouponsCubit() : super(CouponsInitial());

  Future<void> loadCoupons() async {
    emit(CouponsLoading());
    try {
      final data = await AdminService.getAdminCoupons();
      final coupons = (data)
        .map((e) => Coupon.fromJson(e))
        .toList();
      emit(CouponsLoaded(coupons));
    } catch (e) {
      emit(CouponsError(e.toString()));
    }
  }

  Future<void> addCoupon(Map<String, dynamic> coupon) async {
    emit(CouponsLoading());
    try {
      await AdminService.createCoupon(coupon);
      await loadCoupons();
    } catch (e) {
      emit(CouponsError(e.toString()));
    }
  }

  Future<void> editCoupon(int id, Map<String, dynamic> coupon) async {
    emit(CouponsLoading());
    try {
      await AdminService.updateCoupon(id, coupon);
      await loadCoupons();
    } catch (e) {
      emit(CouponsError(e.toString()));
    }
  }

  Future<void> deleteCoupon(int id) async {
    emit(CouponsLoading());
    try {
      await AdminService.deleteCoupon(id);
      await loadCoupons();
    } catch (e) {
      emit(CouponsError(e.toString()));
    }
  }
} 