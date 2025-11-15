// lib/features/provider_rating/presentation/cubit/provider_rating_state.dart
import 'package:equatable/equatable.dart';

import '../domain/entities/provider_aggregate.dart';
import '../domain/entities/review.dart';


abstract class ProviderRatingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProviderRatingInitial extends ProviderRatingState {}

class ProviderRatingLoading extends ProviderRatingState {}

class ProviderRatingLoaded extends ProviderRatingState {
  final ProviderAggregate? aggregate;
  final List<Review> reviews;
  final Map<int, int> breakdown;

  double get averageRating =>
      aggregate?.averageRating ??
          (reviews.isEmpty
              ? 0
              : reviews.map((e) => e.rating).reduce((a, b) => a + b) /
              reviews.length);

  int get totalReviews => aggregate?.totalReviews ?? reviews.length;

  ProviderRatingLoaded({
    required this.aggregate,
    required this.reviews,
    required this.breakdown,
  });

  @override
  List<Object?> get props => [aggregate, reviews, breakdown];
}

class ProviderRatingError extends ProviderRatingState {
  final String message;

  ProviderRatingError(this.message);

  @override
  List<Object?> get props => [message];
}
