import 'package:equatable/equatable.dart';

// الكيان الذي يحمل بيانات التسجيل اللازمة لإرسالها
class ServiceProviderRegistrationParams extends Equatable {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;
  final String city;
  final String region;
  final List<String> serviceCategories;
  final List<String> serviceRegions;
  final String employeeCount;
  final String bio;
  final List<String> availability;
  final String yearsInBusiness;
  final String payment; // Corresponds to hourlyRate
  final bool active;

  const ServiceProviderRegistrationParams({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.city,
    required this.region,
    required this.serviceCategories,
    required this.serviceRegions,
    required this.employeeCount,
    required this.bio,
    required this.availability,
    required this.yearsInBusiness,
    required this.payment,
    required this.active,
  });

  @override
  List<Object?> get props => [
    email, password, firstName, lastName, phone, city, region,
    serviceCategories, serviceRegions, employeeCount, bio,
    availability, yearsInBusiness, payment, active
  ];
}