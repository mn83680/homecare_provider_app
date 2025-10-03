import 'package:equatable/equatable.dart';

class UserAccount extends Equatable {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String city;
  final String region;

  const UserAccount({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.region,
  });

  // ✅ الإضافة الجديدة هنا
  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'city': city,
      'region': region,
    };
  }

  @override
  List<Object?> get props => [firstName, lastName, email, phone, city, region];
}