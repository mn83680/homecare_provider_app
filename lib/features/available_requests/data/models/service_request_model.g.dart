// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceRequestModel _$ServiceRequestModelFromJson(Map<String, dynamic> json) =>
    ServiceRequestModel(
      id: (json['id'] as num).toInt(),
      serviceType: json['service_type'] as String,
      city: json['city'] as String,
      region: json['region'] as String,
      description: json['description'] as String,
      budgetType: json['budget_type'] as String,
      status: json['status'] as String,
      preferredDate: json['preferred_date'] as String?,
    );

Map<String, dynamic> _$ServiceRequestModelToJson(
        ServiceRequestModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city': instance.city,
      'region': instance.region,
      'description': instance.description,
      'status': instance.status,
      'service_type': instance.serviceType,
      'budget_type': instance.budgetType,
      'preferred_date': instance.preferredDate,
    };
