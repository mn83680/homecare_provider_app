
import '../domain/entities/offer_entity.dart';

abstract class MyOffersState {}

class MyOffersInitial extends MyOffersState {}

class MyOffersLoading extends MyOffersState {}

class MyOffersLoaded extends MyOffersState {
  final List<OfferEntity> items;
  MyOffersLoaded(this.items);
}

class MyOffersError extends MyOffersState {
  final String message;
  MyOffersError(this.message);
}
