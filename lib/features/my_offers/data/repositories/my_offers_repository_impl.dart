
import '../../domain/entities/offer_entity.dart';
import '../../domain/repositories/my_offers_repository.dart';
import '../datasources/my_offers_remote_data_source.dart';
import '../../../../core/errors/exceptions.dart';

class MyOffersRepositoryImpl implements MyOffersRepository {
  final MyOffersRemoteDataSource remoteDataSource;

  MyOffersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<OfferEntity>> getMyOffers({String? status}) async {
    try {
      return await remoteDataSource.fetchMyOffers(status: status);
    } on ServerException {
      rethrow;
    }
  }
}