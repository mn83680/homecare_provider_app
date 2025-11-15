import '../../../services_management/domain/entities/ServiceEntity.dart';

abstract class ServicesState {
  const ServicesState();
}

class ServicesInitial extends ServicesState {
  const ServicesInitial();
}

class ServicesLoading extends ServicesState {
  const ServicesLoading();
}

class ServicesLoaded extends ServicesState {
  final List<ServiceEntity> services;
  const ServicesLoaded(this.services);
}

class ServicesError extends ServicesState {
  final String message;
  const ServicesError(this.message);
}
