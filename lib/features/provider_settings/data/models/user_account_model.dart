import '../../domain/entities/user_account.dart';

class UserAccountModel extends UserAccount {
  const UserAccountModel({
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.phone,
    required super.city,
    required super.region,
  });

  factory UserAccountModel.fromJson(Map<String, dynamic> json) {
    return UserAccountModel(
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      region: json['region'] ?? '',
    );
  }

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
}