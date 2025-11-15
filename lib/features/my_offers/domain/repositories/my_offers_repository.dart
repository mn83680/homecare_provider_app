import '../entities/offer_entity.dart';

abstract class MyOffersRepository {
  Future<List<OfferEntity>> getMyOffers({int page, int limit});
}
