import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../domain/entities/offer_entity.dart';
import '../domain/usecases/get_my_offers.dart';

part 'my_offers_state.dart';

class MyOffersCubit extends Cubit<MyOffersState> {
  final GetMyOffersUseCase _getMyOffersUseCase;

  MyOffersCubit({required GetMyOffersUseCase getMyOffersUseCase})
      : _getMyOffersUseCase = getMyOffersUseCase,
        super(MyOffersInitial());

  Future<void> fetchOffers({String? status}) async {
    emit(MyOffersLoading());
    try {
      final offers = await _getMyOffersUseCase(status: status);
      if (offers.isEmpty) {
        emit(MyOffersEmpty());
      } else {
        emit(MyOffersLoaded(offers));
      }
    } catch (e) {
      emit(MyOffersError(e.toString()));
    }
  }
}