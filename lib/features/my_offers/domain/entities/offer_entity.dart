import 'package:equatable/equatable.dart';

class OfferEntity extends Equatable {
  final int id;
  final int requestId;
  final int providerId;
  final String price;
  final String status;
  final DateTime availableDate;
  final String? serviceType;
  final DateTime createdAt;

  const OfferEntity({
    required this.id,
    required this.requestId,
    required this.providerId,
    required this.price,
    required this.status,
    required this.availableDate,
    this.serviceType,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, requestId, providerId, status, createdAt];
}