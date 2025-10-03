import '../../domain/entities/registration_response.dart';

// نموذج البيانات الذي يتم استقباله من API
class RegistrationResponseModel extends RegistrationResponse {
  const RegistrationResponseModel({
    required super.accessToken,
    required super.refreshToken,
    required super.userId,
  });

  factory RegistrationResponseModel.fromJson(Map<String, dynamic> json) {
    return RegistrationResponseModel(
      accessToken: json['access'],
      refreshToken: json['refresh'],
      userId: json['user_id'],
    );
  }
}