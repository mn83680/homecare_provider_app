// lib/features/available_requests/domain/repositories/available_requests_repository.dart

import '../../../../core/errors/Failure.dart';
import 'package:dartz/dartz.dart';
import '../entities/service_request_entity.dart';

// العقد (Contract) الذي يحدد ما يجب أن يفعله الـ Repository
abstract class AvailableRequestsRepository {
  Future<Either<Failure, List<ServiceRequestEntity>>> getAvailableRequests({
    String? serviceType,
    bool? showNewOnly,
    int page = 1,
    int limit = 10,
  });
}