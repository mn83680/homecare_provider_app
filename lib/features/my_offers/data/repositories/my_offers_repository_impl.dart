import '../../domain/entities/offer_entity.dart';
import '../../domain/repositories/my_offers_repository.dart';
import '../datasources/my_offers_remote_data_source.dart';

class MyOffersRepositoryImpl implements MyOffersRepository {
  final MyOffersRemoteDataSource remote;
  MyOffersRepositoryImpl(this.remote);

  @override
  Future<List<OfferEntity>> getMyOffers({int page = 1, int limit = 20}) async {
    final models = await remote.getMyOffers(page: page, limit: limit);
    return models.map((m) => m.toEntity()).toList();
  }
}
