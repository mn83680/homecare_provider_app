import 'package:dartz/dartz.dart';
import '../../../../core/errors/Failure.dart';
import '../entities/registration_response.dart';
import '../entities/service_provider_registration_params.dart';

// واجهة (عقد) للمستودع تحدد العمليات المتاحة لتسجيل المستخدم
abstract class RegisterRepository {
  Future<Either<Failure, RegistrationResponse>> registerServiceProvider(
      ServiceProviderRegistrationParams params);
}