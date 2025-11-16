import '../entities/service_offer_entity.dart';

abstract class OffersRepository {
  Future<ServiceOfferEntity> createOffer({
    required int requestId,
    required int providerId,
    required String price,
    required String availableDate, // yyyy-MM-dd
    required String availableTime, // HH:mm:ss
    required String estimatedDuration,
    String? materials,
    String? description,
  });

  Future<List<ServiceOfferEntity>> listOffers({int page, int limit});

  // --- 🔽 أضف هذه الدالة الجديدة 🔽 ---
  Future<List<ServiceOfferEntity>> listOffersForRequest({
    required int requestId,
    int page,
    int limit,
  });
// --- 🔼 نهاية الإضافة 🔼 ---
}