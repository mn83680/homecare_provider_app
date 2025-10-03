import 'package:equatable/equatable.dart';

// الكيان الذي يمثل استجابة التسجيل الناجحة
class RegistrationResponse extends Equatable {
  final String accessToken;
  final String refreshToken;
  final int userId;

  const RegistrationResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
  });

  @override
  List<Object?> get props => [accessToken, refreshToken, userId];
}