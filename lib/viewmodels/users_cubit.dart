import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/admin_service.dart';
import '../models/user.dart';

abstract class UsersState {}
class UsersLoading extends UsersState {}
class UsersLoaded extends UsersState {
  final List<User> users;
  final int currentPage;
  final int totalPages;
  final String search;
  UsersLoaded({required this.users, required this.currentPage, required this.totalPages, required this.search});
}
class UsersError extends UsersState {
  final String message;
  UsersError(this.message);
}
class UsersUpdating extends UsersState {}
class UsersDeleting extends UsersState {}

class UsersCubit extends Cubit<UsersState> {
  UsersCubit() : super(UsersLoading());
  int _currentPage = 1;
  int _limit = 20;
  String _search = '';
  int _totalPages = 1;

  Future<void> loadUsers({int? page, String? search}) async {
    emit(UsersLoading());
    try {
      _currentPage = page ?? _currentPage;
      _search = search ?? _search;
      final data = await AdminService.getAdminUsers(page: _currentPage, limit: _limit, search: _search);
      final List<User> users = (data['users'] as List).map((e) => User.fromJson(e)).toList();
      final total = data['total'] ?? users.length;
      _totalPages = (total / _limit).ceil();
      emit(UsersLoaded(users: users, currentPage: _currentPage, totalPages: _totalPages, search: _search));
    } catch (e) {
      emit(UsersError(e.toString()));
    }
  }

  void searchUsers(String search) {
    _search = search;
    loadUsers(page: 1, search: search);
  }

  void goToPage(int page) {
    loadUsers(page: page);
  }

  Future<void> updateUser(int userId, Map<String, dynamic> data) async {
    emit(UsersUpdating());
    try {
      await AdminService.updateUser(userId, data);
      loadUsers();
    } catch (e) {
      emit(UsersError(e.toString()));
    }
  }

  Future<void> deleteUser(int userId) async {
    emit(UsersDeleting());
    try {
      await AdminService.deleteUser(userId);
      loadUsers();
    } catch (e) {
      emit(UsersError(e.toString()));
    }
  }
} 