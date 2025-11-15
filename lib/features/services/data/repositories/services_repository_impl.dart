import '../../../services_management/domain/entities/ServiceEntity.dart';
import '../../domain/repositories/services_repository.dart';
import '../datasources/services_remote_data_source.dart';

class ServicesRepositoryImpl implements ServicesRepository {
  final ServicesRemoteDataSource remote;
  ServicesRepositoryImpl(this.remote);

  @override
  Future<List<ServiceEntity>> getServices() async {
    return await remote.getServiceCategories();
  }
}
