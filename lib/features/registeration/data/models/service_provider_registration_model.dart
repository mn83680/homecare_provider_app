import '../../domain/entities/service_provider_registration_params.dart';

// نموذج البيانات الذي يتم إرساله إلى API
class ServiceProviderRegistrationModel extends ServiceProviderRegistrationParams {
  const ServiceProviderRegistrationModel({
    required super.email,
    required super.password,
    required super.firstName,
    required super.lastName,
    required super.phone,
    required super.city,
    required super.region,
    required super.serviceCategories,
    required super.serviceRegions,
    required super.employeeCount,
    required super.bio,
    required super.availability,
    required super.yearsInBusiness,
    required super.payment,
    required super.active,
  });

  factory ServiceProviderRegistrationModel.fromDomain(
      ServiceProviderRegistrationParams params) {
    return ServiceProviderRegistrationModel(
      email: params.email,
      password: params.password,
      firstName: params.firstName,
      lastName: params.lastName,
      phone: params.phone,
      city: params.city,
      region: params.region,
      serviceCategories: params.serviceCategories,
      serviceRegions: params.serviceRegions,
      employeeCount: params.employeeCount,
      bio: params.bio,
      availability: params.availability,
      yearsInBusiness: params.yearsInBusiness,
      payment: params.payment,
      active: params.active,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'city': city,
      'region': region,
      'serviceCategories': serviceCategories,
      'serviceRegions': serviceRegions,
      'employeeCount': employeeCount,
      'bio': bio,
      'availability': availability,
      'yearsInBusiness': yearsInBusiness,
      'payment': payment,
      'active': active,
    };
  }
}