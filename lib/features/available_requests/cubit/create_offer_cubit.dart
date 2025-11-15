import 'package:bloc/bloc.dart';
import '../domain/repositories/offers_repository.dart';
import 'create_offer_state.dart';

class CreateOfferCubit extends Cubit<CreateOfferState> {
  final OffersRepository repo;
  CreateOfferCubit(this.repo) : super(CreateOfferInitial());

  Future<void> submit({
    required int requestId,
    required int providerId,
    required String price,
    required String availableDate,
    required String availableTime,
    required String estimatedDuration,
    String? materials,
    String? description,
  }) async {
    emit(CreateOfferSubmitting());
    try {
      final offer = await repo.createOffer(
        requestId: requestId,
        providerId: providerId,
        price: price,
        availableDate: availableDate,
        availableTime: availableTime,
        estimatedDuration: estimatedDuration,
        materials: materials,
        description: description,
      );
      emit(CreateOfferSuccess(offer));
    } catch (e) {
      // ✅ يعرض نص رسالة السيرفر بدلاً من "DioException"
      emit(CreateOfferError(e.toString()));
    }
  }
}
