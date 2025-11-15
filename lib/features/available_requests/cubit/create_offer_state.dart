import '../domain/entities/service_offer_entity.dart';

abstract class CreateOfferState {
  const CreateOfferState();
}

class CreateOfferInitial extends CreateOfferState {
  const CreateOfferInitial();
}

class CreateOfferSubmitting extends CreateOfferState {}

class CreateOfferSuccess extends CreateOfferState {
  final ServiceOfferEntity offer;
  const CreateOfferSuccess(this.offer);
}

class CreateOfferError extends CreateOfferState {
  final String message;
  CreateOfferError(this.message);
}
