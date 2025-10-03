// lib/features/available_requests/domain/entities/service_request_entity.dart

import 'package:equatable/equatable.dart';

// هذا هو الكائن النظيف الذي تستخدمه الواجهات الرسومية والـ UseCases
class ServiceRequestEntity extends Equatable {
  final int id;
  final String serviceType;
  final String city;
  final String region;
  final String description;
  final String budgetType;
  final String status;
  final String? preferredDate;

  const ServiceRequestEntity({
    required this.id,
    required this.serviceType,
    required this.city,
    required this.region,
    required this.description,
    required this.budgetType,
    required this.status,
    this.preferredDate,
  });

  @override
  List<Object?> get props => [
    id,
    serviceType,
    city,
    region,
    description,
    budgetType,
    status,
    preferredDate,
  ];
}