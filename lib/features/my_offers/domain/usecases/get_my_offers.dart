import '../entities/offer_entity.dart';
import '../repositories/my_offers_repository.dart';

class GetMyOffers {
  final MyOffersRepository repo;
  GetMyOffers(this.repo);

  Future<List<OfferEntity>> call({int page = 1, int limit = 20}) {
    return repo.getMyOffers(page: page, limit: limit);
  }
}
