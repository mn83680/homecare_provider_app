import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_services.dart';
import 'services_state.dart';

class ServicesCubit extends Cubit<ServicesState> {
  final GetServices getServicesUsecase;
  ServicesCubit(this.getServicesUsecase) : super(const ServicesInitial());

  Future<void> fetchServices() async {
    emit(const ServicesLoading());
    try {
      final list = await getServicesUsecase();
      emit(ServicesLoaded(list));
    } catch (e) {
      emit(ServicesError(e.toString()));
    }
  }
}
