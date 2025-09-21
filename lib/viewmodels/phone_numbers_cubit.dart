import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/phone_number.dart';
import '../services/admin_service.dart';

part 'phone_numbers_state.dart';

class PhoneNumbersCubit extends Cubit<PhoneNumbersState> {
  PhoneNumbersCubit() : super(PhoneNumbersInitial());

  Future<void> loadPhoneNumbers() async {
    emit(PhoneNumbersLoading());
    try {
      final data = await AdminService.getSiteSettings();
      // Assume phone numbers are in a list under 'phone_numbers' key
      final numbers = (data['phone_numbers'] as List?)?.map((e) => PhoneNumber.fromJson(e)).toList() ?? [];
      emit(PhoneNumbersLoaded(numbers));
    } catch (e) {
      emit(PhoneNumbersError(e.toString()));
    }
  }
} 