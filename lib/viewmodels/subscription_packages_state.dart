part of 'subscription_packages_cubit.dart';

abstract class SubscriptionPackagesState {}
class SubscriptionPackagesInitial extends SubscriptionPackagesState {}
class SubscriptionPackagesLoading extends SubscriptionPackagesState {}
class SubscriptionPackagesLoaded extends SubscriptionPackagesState {
  final List<SubscriptionPackage> packages;
  SubscriptionPackagesLoaded(this.packages);
}
class SubscriptionPackagesError extends SubscriptionPackagesState {
  final String message;
  SubscriptionPackagesError(this.message);
} 