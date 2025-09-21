import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

abstract class LoginState {}
class LoginInitial extends LoginState {}
class LoginLoading extends LoginState {}
class LoginSuccess extends LoginState {
  final String token;
  final Map<String, dynamic> user;
  LoginSuccess(this.token, this.user);
}
class LoginError extends LoginState {
  final String message;
  LoginError(this.message);
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  Future<void> login(String email, String password) async {
    emit(LoginLoading());
    try {
      final result = await AdminService.adminLoginWithUser(email: email, password: password);
      final token = result['token'] as String;
      final user = result['user'] as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('user', jsonEncode(user));
      emit(LoginSuccess(token, user));
    } catch (e) {
      // Improved error handling similar to Header.tsx
      String errorMessage = 'Login failed';
      
      if (e.toString().contains('Invalid credentials')) {
        errorMessage = 'Invalid email or password';
      } else if (e.toString().contains('Access denied')) {
        errorMessage = 'Access denied: Not an admin';
      } else if (e.toString().contains('required')) {
        errorMessage = 'Email and password are required';
      } else if (e.toString().contains('already exists')) {
        errorMessage = 'Email or phone already exists';
      } else if (e.toString().contains('Server Error')) {
        errorMessage = 'Server error. Please try again later.';
      } else if (e.toString().contains('Network')) {
        errorMessage = 'Network error. Please check your connection.';
      } else {
        // Extract error message from the exception
        final errorStr = e.toString();
        if (errorStr.contains('Exception: ')) {
          errorMessage = errorStr.split('Exception: ').last;
        } else {
          errorMessage = errorStr;
        }
      }
      
      emit(LoginError(errorMessage));
    }
  }
} 