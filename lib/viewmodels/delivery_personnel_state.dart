part of 'delivery_personnel_cubit.dart';

abstract class DeliveryPersonnelState {}
class DeliveryPersonnelInitial extends DeliveryPersonnelState {}
class DeliveryPersonnelLoading extends DeliveryPersonnelState {}
class DeliveryPersonnelLoaded extends DeliveryPersonnelState {
  final List<DeliveryPersonnel> personnel;
  DeliveryPersonnelLoaded(this.personnel);
}
class DeliveryPersonnelError extends DeliveryPersonnelState {
  final String message;
  DeliveryPersonnelError(this.message);
} 