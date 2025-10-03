// lib/features/available_requests/data/models/service_request_model.dart

import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/service_request_entity.dart';

part 'service_request_model.g.dart'; // ستحتاج إلى تشغيل build_runner لإنشاء هذا الملف

@JsonSerializable()
class ServiceRequestModel extends ServiceRequestEntity {
  @override
  @JsonKey(name: 'service_type')
  final String serviceType;

  @override
  @JsonKey(name: 'budget_type')
  final String budgetType;

  @override
  @JsonKey(name: 'preferred_date')
  final String? preferredDate;

  const ServiceRequestModel({
    required int id,
    required this.serviceType,
    required String city,
    required String region,
    required String description,
    required this.budgetType,
    required String status,
    this.preferredDate,
  }) : super(
    id: id,
    serviceType: serviceType,
    city: city,
    region: region,
    description: description,
    budgetType: budgetType,
    status: status,
    preferredDate: preferredDate,
  );

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ServiceRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceRequestModelToJson(this);
}