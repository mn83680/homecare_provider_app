// lib/features/available_requests/domain/usecases/get_available_requests.dart

import '../../../../core/errors/Failure.dart';
import 'package:dartz/dartz.dart';
import '../entities/service_request_entity.dart';
import '../repositories/available_requests_repository.dart';

class GetAvailableRequestsUseCase {
  final AvailableRequestsRepository repository;

  GetAvailableRequestsUseCase(this.repository);

  // الـ UseCase يقوم باستدعاء دالة واحدة فقط
  Future<Either<Failure, List<ServiceRequestEntity>>> call({
    String? serviceType,
    bool? showNewOnly,
    int page = 1, // إضافة التقسيم
    int limit = 10, // إضافة التقسيم
  }) async {
    return await repository.getAvailableRequests(
      serviceType: serviceType,
      showNewOnly: showNewOnly,
      page: page, // تمرير التقسيم
      limit: limit, // تمرير التقسيم
    );
  }
}