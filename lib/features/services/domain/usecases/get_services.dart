import '../../../services_management/domain/entities/ServiceEntity.dart';
import '../repositories/services_repository.dart';

class GetServices {
  final ServicesRepository repo;
  GetServices(this.repo);

  Future<List<ServiceEntity>> call() => repo.getServices();
}
