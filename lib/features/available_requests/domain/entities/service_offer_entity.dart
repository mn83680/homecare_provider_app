class ServiceOfferEntity {
  final int? id;
  final int requestId;
  final int providerId;
  final String price; // decimal as string
  final String availableDate; // yyyy-MM-dd
  final String availableTime; // HH:mm:ss
  final String estimatedDuration; // decimal as string
  final String? materials;
  final String? description;
  final String? status; // pending/accepted/...
  final DateTime? createdAt;
  final String? serviceType;

  const ServiceOfferEntity({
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
}
