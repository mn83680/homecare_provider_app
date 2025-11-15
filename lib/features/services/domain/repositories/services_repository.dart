import '../../../services_management/domain/entities/ServiceEntity.dart';

abstract class ServicesRepository {
  Future<List<ServiceEntity>> getServices();
}
