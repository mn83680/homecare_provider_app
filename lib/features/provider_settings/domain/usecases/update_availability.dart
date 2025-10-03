import 'package:dartz/dartz.dart';
import '../repositories/provider_settings_repository.dart';
import '../entities/technical_profile.dart';

class UpdateAvailability {
  final ProviderSettingsRepository repository;

  UpdateAvailability(this.repository);

  Future<Either<Failure, TechnicalProfile>> call(String userId, Map<String, dynamic> data) {
    // This use case can reuse the updateTechnicalProfile repository method
    return repository.updateTechnicalProfile(userId, data);
  }
}