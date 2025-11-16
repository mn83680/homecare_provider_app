import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';

import '../domain/entities/service_request_entity.dart';
import '../domain/usecases/get_available_requests.dart';
import 'available_requests_state.dart';

import '../../../../core/errors/Failure.dart';

class AvailableRequestsCubit extends Cubit<AvailableRequestsState> {
  final GetAvailableRequestsUseCase getAvailableRequestsUseCase;

  AvailableRequestsCubit({required this.getAvailableRequestsUseCase})
      : super(AvailableRequestsInitial());

  // --- Paging state ---
  static const int _limit = 10;
  int _page = 1;
  bool _isPaging = false;
  bool _hasMore = true;

  // --- Last filters (to reuse when loading more) ---
  String? _serviceType;
  bool _showNewOnly = false; // نُخزّنها Bool، ونحوّلها لاحقًا إلى null أو true فقط
  double _minBudget = 0;

  // --- Public API (called by UI) ---

  /// طلب أولي أو مع تغيير فلاتر — يعيد ضبط الصفحة ويجلب page=1
  Future<void> fetchAvailableRequests({
    String? serviceType,
    bool? showNewOnly,
    double minBudget = 0,
  }) async {
    _serviceType = serviceType;
    _showNewOnly = showNewOnly == true; // خزّنها كبول صارم
    _minBudget = minBudget;

    _page = 1;
    _hasMore = true;
    _isPaging = false;

    emit(AvailableRequestsLoading());

    final Either<Failure, List<ServiceRequestEntity>> res =
    await getAvailableRequestsUseCase(
      serviceType: _serviceType,
      // المفتاح: نرسل null عندما تكون false حتى لا يظهر الباراميتر في الطلب
      showNewOnly: _showNewOnly ? true : null,
      page: _page,
      limit: _limit,
    );

    res.fold(
          (f) => emit(AvailableRequestsError(f.message)),
          (items) {
        final filtered = _applyMinBudget(items, _minBudget);
        _hasMore = items.length >= _limit;
        emit(AvailableRequestsLoaded(filtered));
      },
    );
  }

  /// تحميل الصفحة التالية — لا يغيّر `_page` إلا بعد نجاح النداء
  Future<void> loadMore() async {
    final current = state;
    if (current is! AvailableRequestsLoaded) return;
    if (_isPaging || !_hasMore) return;

    _isPaging = true;
    final nextPage = _page + 1;

    final Either<Failure, List<ServiceRequestEntity>> res =
    await getAvailableRequestsUseCase(
      serviceType: _serviceType,
      // نفس المبدأ هنا
      showNewOnly: _showNewOnly ? true : null,
      page: nextPage,
      limit: _limit,
    );

    res.fold(
          (f) {
        emit(AvailableRequestsError(f.message));
        emit(AvailableRequestsLoaded(current.requests));
        _isPaging = false;
      },
          (items) {
        final filtered = _applyMinBudget(items, _minBudget);
        if (items.isEmpty) {
          _hasMore = false;
          _isPaging = false;
          return;
        }
        _page = nextPage;
        _hasMore = items.length >= _limit;
        emit(AvailableRequestsLoaded([...current.requests, ...filtered]));
        _isPaging = false;
      },
    );
  }

  // --- Helpers ---
  List<ServiceRequestEntity> _applyMinBudget(
      List<ServiceRequestEntity> list, double min) {
    if (min <= 0) return list;
    // يتم تطبيق الفلتر هنا: أكبر من أو يساوي
    return list.where((r) => _minOfRequest(r) >= min).toList();
  }

  double _parseDouble(String? v) => double.tryParse(v ?? '') ?? 0;

  // --- 🔽 تم تصحيح هذه الدالة 🔽 ---
  double _minOfRequest(ServiceRequestEntity r) {
    final type = (r.budgetType).toLowerCase();

    if (type == 'hourly') {
      // إذا كان الطلب بالساعة، نأخذ الحد الأدنى للساعة فقط
      final min = _parseDouble(r.budgetMinHourly);
      return min;
    }

    // إذا كان الطلب مقطوعاً (fixed)، نأخذ السعر المقطوع
    return _parseDouble(r.fixedPriceOffer);
  }
// --- 🔼 نهاية التصحيح 🔼 ---
}