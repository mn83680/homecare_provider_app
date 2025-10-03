import 'package:dartz/dartz.dart';
import '../repositories/provider_settings_repository.dart';
import '../entities/technical_profile.dart';

class UpdateTechnicalProfile {
  final ProviderSettingsRepository repository;

  UpdateTechnicalProfile(this.repository);

  Future<Either<Failure, TechnicalProfile>> call(String userId, Map<String, dynamic> data) {
    return repository.updateTechnicalProfile(userId, data);
  }
}