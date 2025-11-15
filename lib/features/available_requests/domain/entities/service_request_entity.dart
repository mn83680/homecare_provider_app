// domain/entities/service_request_entity.dart
import 'package:equatable/equatable.dart';

class ServiceRequestEntity extends Equatable {
  final int id;
  final String serviceType;           // "Cleaning", "Plumbing", ...
  final String city;                  // "Damascus"
  final String region;                // "Old Damascus"
  final String description;
  final String budgetType;            // "hourly" | "fixed"
  final String status;
  final String? preferredDate;        // e.g. "Wednesday"
  final String? preferredTime;        // e.g. "Evening (4PM - 8PM)" or "Morning (8AM - 12PM)"
  final String? scheduleType;         // "specific" | "flexible"
  final List<String>? flexibleScheduleDays;
  final List<String>? flexibleTimeSlots;
  final String? budgetMinHourly;
  final String? budgetMaxHourly;
  final String? fixedPriceOffer;
  final List<String>? preferredQualifications;
  final DateTime? createdAt;
  final String? phoneNumber;          // NEW

  const ServiceRequestEntity({
    required this.id,
    required this.serviceType,
    required this.city,
    required this.region,
    required this.description,
    required this.budgetType,
    required this.status,
    this.preferredDate,
    this.preferredTime,
    this.scheduleType,
    this.flexibleScheduleDays,
    this.flexibleTimeSlots,
    this.budgetMinHourly,
    this.budgetMaxHourly,
    this.fixedPriceOffer,
    this.preferredQualifications,
    this.createdAt,
    this.phoneNumber,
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
    preferredTime,
    scheduleType,
    flexibleScheduleDays,
    flexibleTimeSlots,
    budgetMinHourly,
    budgetMaxHourly,
    fixedPriceOffer,
    preferredQualifications,
    createdAt,
    phoneNumber,
  ];
}
