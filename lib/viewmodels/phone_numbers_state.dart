part of 'phone_numbers_cubit.dart';

abstract class PhoneNumbersState {}
class PhoneNumbersInitial extends PhoneNumbersState {}
class PhoneNumbersLoading extends PhoneNumbersState {}
class PhoneNumbersLoaded extends PhoneNumbersState {
  final List<PhoneNumber> numbers;
  PhoneNumbersLoaded(this.numbers);
}
class PhoneNumbersError extends PhoneNumbersState {
  final String message;
  PhoneNumbersError(this.message);
} 