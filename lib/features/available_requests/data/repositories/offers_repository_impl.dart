import '../../domain/entities/service_offer_entity.dart';
import '../../domain/repositories/offers_repository.dart';
import '../datasources/offers_remote_data_source.dart';
import '../models/service_offer_model.dart';

class OffersRepositoryImpl implements OffersRepository {
  final OffersRemoteDataSource remote;
  OffersRepositoryImpl(this.remote);

  @override
  Future<ServiceOfferEntity> createOffer({
    required int requestId,
    required int providerId,
    required String price,
    required String availableDate,
    required String availableTime,
    required String estimatedDuration,
    String? materials,
    String? description,
  }) async {
    final json = await remote.createOffer(
      requestId: requestId,
      providerId: providerId,
      price: price,
      availableDate: availableDate,
      availableTime: availableTime,
      estimatedDuration: estimatedDuration,
      materials: materials,
      description: description,
    );
    return ServiceOfferModel.fromJson(json).toEntity();
  }

  @override
  Future<List<ServiceOfferEntity>> listOffers({int page = 1, int limit = 20}) async {
    final list = await remote.listOffers(page: page, limit: limit);
    return list.map((e) => ServiceOfferModel.fromJson(e).toEntity()).toList();
  }

  // --- 🔽 أضف هذه الدالة الجديدة 🔽 ---
  @override
  Future<List<ServiceOfferEntity>> listOffersForRequest({
    required int requestId,
    int page = 1,
    int limit = 20,
  }) async {
    final list = await remote.listOffersForRequest(
      requestId: requestId,
      page: page,
      limit: limit,
    );
    return list.map((e) => ServiceOfferModel.fromJson(e).toEntity()).toList();
  }
// --- 🔼 نهاية الإضافة 🔼 ---
}