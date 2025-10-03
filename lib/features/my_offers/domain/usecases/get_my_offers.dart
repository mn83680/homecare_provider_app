import '../entities/offer_entity.dart';
import '../repositories/my_offers_repository.dart';

class GetMyOffersUseCase {
  final MyOffersRepository repository;

  GetMyOffersUseCase(this.repository);

  Future<List<OfferEntity>> call({String? status}) {
    return repository.getMyOffers(status: status);
  }
}