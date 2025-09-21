import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';

abstract class UsersState {}
class UsersInitial extends UsersState {}
class UsersLoading extends UsersState {}
class UsersLoaded extends UsersState {
  final List<dynamic> users;
  UsersLoaded(this.users);
}
class UsersError extends UsersState {
  final String message;
  UsersError(this.message);
}

class UsersCubit extends Cubit<UsersState> {
  UsersCubit() : super(UsersInitial());

  Future<void> loadUsers() async {
    emit(UsersLoading());
    try {
      final response = await AdminService.getAdminUsers();
      emit(UsersLoaded(response['users']));
    } catch (e) {
      emit(UsersError(e.toString()));
    }
  }
} 