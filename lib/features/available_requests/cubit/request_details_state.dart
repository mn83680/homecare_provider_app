import '../domain/entities/service_offer_entity.dart';
import 'package:equatable/equatable.dart';

abstract class RequestDetailsState extends Equatable {
  const RequestDetailsState();
  @override
  List<Object> get props => [];
}

class RequestDetailsInitial extends RequestDetailsState {}

class RequestDetailsLoading extends RequestDetailsState {}

class RequestDetailsLoaded extends RequestDetailsState {
  // 🔽 ستحتوي الحالة على قائمة العروض
  final List<ServiceOfferEntity> offers;
  const RequestDetailsLoaded(this.offers);
  @override
  List<Object> get props => [offers];
}

class RequestDetailsError extends RequestDetailsState {
  final String message;
  const RequestDetailsError(this.message);
  @override
  List<Object> get props => [message];
}