class OfferEntity {
  final int id;
  final int requestId;
  final int providerId;
  final String price;               // server: string($decimal)
  final String availableDate;       // server: string($date)
  final String availableTime;       // server: string
  final double estimatedDuration;   // server: string($decimal) لكن نعوّمه
  final String? materials;          // nullable
  final String? description;        // nullable
  final String status;              // pending/accepted/rejected/expired
  final String? serviceType;        // readOnly بالـ swagger

  OfferEntity({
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
}
