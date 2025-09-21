import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/review.dart';
import '../services/admin_service.dart';

part 'reviews_state.dart';

class ReviewsCubit extends Cubit<ReviewsState> {
  ReviewsCubit() : super(ReviewsInitial());

  Future<void> loadReviews() async {
    emit(ReviewsLoading());
    try {
      final data = await AdminService.getAdminReviews();
      final reviews = (data['data'] as List)
        .map((e) => Review.fromJson(e))
        .toList();
      emit(ReviewsLoaded(reviews));
    } catch (e) {
      emit(ReviewsError(e.toString()));
    }
  }

  Future<void> searchReviews({int page = 1, int limit = 20, String search = ''}) async {
    emit(ReviewsLoading());
    try {
      final data = await AdminService.getAdminReviews(page: page, limit: limit, search: search);
      final reviews = (data['data'] as List)
        .map((e) => Review.fromJson(e))
        .toList();
      final total = data['total'] ?? reviews.length;
      emit(ReviewsLoaded(reviews, total: total, page: page));
    } catch (e) {
      emit(ReviewsError(e.toString()));
    }
  }

  Future<void> updateReview(int id, Map<String, dynamic> data, {int page = 1, int limit = 20, String search = ''}) async {
    emit(ReviewsLoading());
    try {
      await AdminService.updateAdminReview(id, data);
      await searchReviews(page: page, limit: limit, search: search);
    } catch (e) {
      emit(ReviewsError(e.toString()));
    }
  }

  Future<void> deleteReview(int id, {int page = 1, int limit = 20, String search = ''}) async {
    emit(ReviewsLoading());
    try {
      await AdminService.deleteAdminReview(id);
      await searchReviews(page: page, limit: limit, search: search);
    } catch (e) {
      emit(ReviewsError(e.toString()));
    }
  }

  Future<List<dynamic>> exportReviews({String search = ''}) async {
    try {
      final data = await AdminService.exportReviewsToExcel(search: search);
      return data;
    } catch (e) {
      return [];
    }
  }
} 