part of 'reviews_cubit.dart';

abstract class ReviewsState {}
class ReviewsInitial extends ReviewsState {}
class ReviewsLoading extends ReviewsState {}
class ReviewsLoaded extends ReviewsState {
  final List<Review> reviews;
  final int? total;
  final int? page;
  ReviewsLoaded(this.reviews, {this.total, this.page});
}
class ReviewsError extends ReviewsState {
  final String message;
  ReviewsError(this.message);
} 