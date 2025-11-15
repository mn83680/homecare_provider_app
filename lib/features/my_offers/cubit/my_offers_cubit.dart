import 'package:flutter/foundation.dart'; // ⭐️ إضافة
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/usecases/get_my_offers.dart';
import 'my_offers_state.dart';

class MyOffersCubit extends Cubit<MyOffersState> {
  final GetMyOffers getMyOffersUseCase;
  MyOffersCubit({required this.getMyOffersUseCase}) : super(MyOffersInitial());

  Future<void> fetch({int page = 1, int limit = 20}) async {
    emit(MyOffersLoading());
    try {
      final items = await getMyOffersUseCase(page: page, limit: limit);

      // --- ⭐️ بداية الكود التشخيصي ---
      debugPrint("✅ MyOffersCubit: ${items.length} items loaded successfully.");
      // --- ⭐️ نهاية الكود التشخيصي ---

      emit(MyOffersLoaded(items));

    } catch (e, s) { // ⭐️ تعديل: إضافة 's'

      // --- ⭐️ بداية الكود التشخيصي ---
      debugPrint("❌ MyOffersCubit Error: $e");
      debugPrint(s.toString()); // طباعة مكان الخطأ
      // --- ⭐️ نهاية الكود التشخيصي ---

      emit(MyOffersError(e.toString()));
    }
  }
}