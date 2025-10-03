import '../../domain/entities/offer_entity.dart';

class OfferModel extends OfferEntity {
  const OfferModel({
    required super.id,
    required super.requestId,
    required super.providerId,
    required super.price,
    required super.status,
    required super.availableDate,
    super.serviceType,
    required super.createdAt,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'],
      requestId: json['requestId'],
      providerId: json['providerId'],
      price: json['price'],
      status: json['status'] ?? 'pending',
      availableDate: DateTime.parse(json['availableDate']),
      serviceType: json['serviceType'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}