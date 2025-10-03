// lib/features/available_requests/presentation/cubit/available_requests_cubit.dart

import 'package:bloc/bloc.dart';
import '../domain/usecases/get_available_requests.dart';
import 'available_requests_state.dart';

class AvailableRequestsCubit extends Cubit<AvailableRequestsState> {
  final GetAvailableRequestsUseCase getAvailableRequestsUseCase;

  // حالة التقسيم الحالية
  int currentPage = 1;
  static const int limitPerPage = 10;

  AvailableRequestsCubit({required this.getAvailableRequestsUseCase})
      : super(AvailableRequestsInitial());

  Future<void> fetchAvailableRequests({
    String? serviceType,
    bool? showNewOnly,
    int page = 1, // تحديد الصفحة المراد جلبها
  }) async {
    // فقط اعرض شريط التحميل للصفحة الأولى
    if (page == 1) {
      emit(AvailableRequestsLoading());
    }

    final result = await getAvailableRequestsUseCase.call(
      serviceType: serviceType,
      showNewOnly: showNewOnly,
      page: page,
      limit: limitPerPage,
    );

    result.fold(
          (failure) => emit(AvailableRequestsError(failure.message)),
          (requests) {
        // تحديث رقم الصفحة الحالية بنجاح
        currentPage = page;
        emit(AvailableRequestsLoaded(requests));
      },
    );
  }
}