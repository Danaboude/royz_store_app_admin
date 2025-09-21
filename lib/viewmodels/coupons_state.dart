part of 'coupons_cubit.dart';

abstract class CouponsState {}
class CouponsInitial extends CouponsState {}
class CouponsLoading extends CouponsState {}
class CouponsLoaded extends CouponsState {
  final List<Coupon> coupons;
  CouponsLoaded(this.coupons);
}
class CouponsError extends CouponsState {
  final String message;
  CouponsError(this.message);
} 