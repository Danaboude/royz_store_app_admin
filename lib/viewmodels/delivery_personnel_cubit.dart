import 'package:ecommerce_mobile_royz_admin/services/delivery_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/delivery_personnel.dart';

part 'delivery_personnel_state.dart';

class DeliveryPersonnelCubit extends Cubit<DeliveryPersonnelState> {
  DeliveryPersonnelCubit() : super(DeliveryPersonnelInitial());

  Future<void> loadDeliveryPersonnel() async {
    emit(DeliveryPersonnelLoading());
    try {
      final data = await DeliveryService.getDeliveryPersonnel();
      final personnel = (data)
        .map((e) => DeliveryPersonnel.fromJson(e))
        .toList();
      emit(DeliveryPersonnelLoaded(personnel));
    } catch (e) {
      emit(DeliveryPersonnelError(e.toString()));
    }
  }

  Future<void> addDeliveryPersonnel(Map<String, dynamic> personnel) async {
    emit(DeliveryPersonnelLoading());
    try {
      await DeliveryService.createDeliveryPersonnel(personnel);
      await loadDeliveryPersonnel();
    } catch (e) {
      emit(DeliveryPersonnelError(e.toString()));
    }
  }

  Future<void> updateDeliveryPersonnel(int id, Map<String, dynamic> personnel) async {
    emit(DeliveryPersonnelLoading());
    try {
      await DeliveryService.updateDeliveryPersonnel(id, personnel);
      await loadDeliveryPersonnel();
    } catch (e) {
      emit(DeliveryPersonnelError(e.toString()));
    }
  }

  Future<void> deleteDeliveryPersonnel(int id) async {
    emit(DeliveryPersonnelLoading());
    try {
      await DeliveryService.deleteDeliveryPersonnel(id);
      await loadDeliveryPersonnel();
    } catch (e) {
      emit(DeliveryPersonnelError(e.toString()));
    }
  }

  Future<Map<String, dynamic>?> loadEarnings(int id) async {
    try {
      final data = await DeliveryService.getDeliveryPersonnelEarnings(id);
      return data;
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>> loadZones() async {
    try {
      final data = await DeliveryService.getDeliveryZones();
      return data;
    } catch (e) {
      return [];
    }
  }
} 