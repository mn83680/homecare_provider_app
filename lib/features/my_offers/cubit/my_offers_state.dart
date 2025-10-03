part of 'my_offers_cubit.dart';

abstract class MyOffersState extends Equatable {
  const MyOffersState();
  @override
  List<Object> get props => [];
}

class MyOffersInitial extends MyOffersState {}

class MyOffersLoading extends MyOffersState {}

class MyOffersLoaded extends MyOffersState {
  final List<OfferEntity> offers;
  const MyOffersLoaded(this.offers);
  @override
  List<Object> get props => [offers];
}

class MyOffersEmpty extends MyOffersState {}

class MyOffersError extends MyOffersState {
  final String message;
  const MyOffersError(this.message);
  @override
  List<Object> get props => [message];
}