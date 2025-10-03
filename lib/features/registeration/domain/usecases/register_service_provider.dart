import 'package:dartz/dartz.dart';
import '../../../../core/errors/Failure.dart';
import '../../../../core/usecases/usecases.dart';
import '../entities/registration_response.dart';
import '../entities/service_provider_registration_params.dart';
import '../repositories/register_repository.dart';

// حالة الاستخدام التي تنفذ عملية تسجيل مقدم الخدمة
class RegisterServiceProviderUseCase
    implements UseCase<RegistrationResponse, ServiceProviderRegistrationParams> {
  final RegisterRepository repository;

  RegisterServiceProviderUseCase(this.repository);

  @override
  Future<Either<Failure, RegistrationResponse>> call(
      ServiceProviderRegistrationParams params) async {
    return await repository.registerServiceProvider(params);
  }
}