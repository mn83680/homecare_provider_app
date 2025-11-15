import '../../domain/entities/offer_entity.dart';

class OfferModel {
  final int id;
  final int requestId;
  final int providerId;
  final String price;
  final String availableDate;
  final String availableTime;
  final double estimatedDuration;
  final String status;
  final String? materials;
  final String? description;
  final String? serviceType;

  OfferModel({
    required this.id,
    required this.requestId,
    required this.providerId,
    required this.price,
    required this.availableDate,
    required this.availableTime,
    required this.estimatedDuration,
    required this.status,
    this.materials,
    this.description,
    this.serviceType,
  });

  factory OfferModel.fromJson(Map<String, dynamic> j) {
    // بعض السيرفرات ترجع الحقول camelCase وأحيانًا snake_case
    // نقرأ الآمن الاثنين.
    final est = j['estimatedDuration'] ?? j['estimated_duration'];
    final estNum = est is num ? est.toDouble() : double.tryParse('$est') ?? 0.0;

    return OfferModel(
      id: j['id'] is String ? int.tryParse(j['id']) ?? 0 : (j['id'] ?? 0),
      requestId: j['requestId'] is String ? int.tryParse(j['requestId']) ?? 0 : (j['requestId'] ?? 0),
      providerId: j['providerId'] is String ? int.tryParse(j['providerId']) ?? 0 : (j['providerId'] ?? 0),
      price: '${j['price'] ?? ''}',
      availableDate: '${j['availableDate'] ?? j['available_date'] ?? ''}',
      availableTime: '${j['availableTime'] ?? j['available_time'] ?? ''}',
      estimatedDuration: estNum,
      status: '${j['status'] ?? ''}',
      materials: j['materials']?.toString(),
      description: j['description']?.toString(),
      serviceType: j['serviceType']?.toString(),
    );
  }

  OfferEntity toEntity() => OfferEntity(
    id: id,
    requestId: requestId,
    providerId: providerId,
    price: price,
    availableDate: availableDate,
    availableTime: availableTime,
    estimatedDuration: estimatedDuration,
    status: status,
    materials: materials,
    description: description,
    serviceType: serviceType,
  );
}
