import '../../domain/entities/service_offer_entity.dart';

class ServiceOfferModel {
  final int? id;
  final int requestId;
  final int providerId;
  final String price;
  final String availableDate;
  final String availableTime;
  final String estimatedDuration;
  final String? materials;
  final String? description;
  final String? status;
  final DateTime? createdAt;
  final String? serviceType;

  ServiceOfferModel({
    this.id,
    required this.requestId,
    required this.providerId,
    required this.price,
    required this.availableDate,
    required this.availableTime,
    required this.estimatedDuration,
    this.materials,
    this.description,
    this.status,
    this.createdAt,
    this.serviceType,
  });

  factory ServiceOfferModel.fromJson(Map<String, dynamic> json) {
    return ServiceOfferModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      requestId: json['requestId'] is int ? json['requestId'] : int.tryParse('${json['requestId']}') ?? 0,
      providerId: json['providerId'] is int ? json['providerId'] : int.tryParse('${json['providerId']}') ?? 0,
      price: '${json['price'] ?? ''}',
      availableDate: '${json['availableDate'] ?? ''}',
      availableTime: '${json['availableTime'] ?? ''}',
      estimatedDuration: '${json['estimatedDuration'] ?? ''}',
      materials: json['materials']?.toString(),
      description: json['description']?.toString(),
      status: json['status']?.toString(),
      createdAt: (json['createdAt'] != null) ? DateTime.tryParse('${json['createdAt']}') : null,
      serviceType: json['serviceType']?.toString(),
    );
  }

  ServiceOfferEntity toEntity() => ServiceOfferEntity(
    id: id,
    requestId: requestId,
    providerId: providerId,
    price: price,
    availableDate: availableDate,
    availableTime: availableTime,
    estimatedDuration: estimatedDuration,
    materials: materials,
    description: description,
    status: status,
    createdAt: createdAt,
    serviceType: serviceType,
  );
}
