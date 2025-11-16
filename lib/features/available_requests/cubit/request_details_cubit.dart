import 'package:bloc/bloc.dart';
import '../domain/repositories/offers_repository.dart';
import 'request_details_state.dart';

class RequestDetailsCubit extends Cubit<RequestDetailsState> {
  final OffersRepository repo;
  RequestDetailsCubit(this.repo) : super(RequestDetailsInitial());

  Future<void> fetchOffers(int requestId) async {
    emit(RequestDetailsLoading());
    try {
      // 🔽 استدعاء الدالة الجديدة من الـ Repository
      final offers = await repo.listOffersForRequest(
        requestId: requestId,
        page: 1,
        limit: 100, // جلب كل العروض (أو يمكنك إضافة Paging)
      );
      emit(RequestDetailsLoaded(offers));
    } catch (e) {
      emit(RequestDetailsError(e.toString()));
    }
  }
}