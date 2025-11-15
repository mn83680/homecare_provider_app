import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/offer_model.dart';

abstract class MyOffersRemoteDataSource {
  Future<List<OfferModel>> getMyOffers({int page = 1, int limit = 20});
}

class MyOffersRemoteDataSourceImpl implements MyOffersRemoteDataSource {
  final Dio dio;
  MyOffersRemoteDataSourceImpl(this.dio);

  @override
  Future<List<OfferModel>> getMyOffers({int page = 1, int limit = 20}) async {
    final res = await dio.get(
      '/offers/',
      queryParameters: {'page': page, 'limit': limit},
    );

    // --- ⭐️ الكود التشخيصي (يمكنك إبقاءه أو حذفه) ---
    debugPrint("--- RAW DATA from /api/offers/ ---");
    debugPrint(res.data.toString());
    debugPrint("---------------------------------");
    // --- ⭐️ نهاية الكود التشخيصي ---

    final data = res.data;
    List listJson;
    String? debugWarning; // ⭐️ للتشخيص

    if (data is List) {
      listJson = data;
    } else if (data is Map && data['results'] is List) {
      // (الحالة القديمة)
      listJson = data['results'];
    } else if (data is Map && data['data'] is Map && data['data']['offers'] is List) {
      // ⭐️⭐️⭐️⭐️
      // (الحالة الصحيحة بناءً على السجل)
      // ⭐️⭐️⭐️⭐️
      listJson = data['data']['offers'];
    } else {
      debugWarning = "Warning: API response is not a List, nor {results: [...]}, nor {data: {offers: [...]}}";
      listJson = const [];
    }

    if(debugWarning != null) {
      debugPrint("❌ MyOffersRemoteDataSource: $debugWarning");
    }

    return listJson.map<OfferModel>((e) => OfferModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
}