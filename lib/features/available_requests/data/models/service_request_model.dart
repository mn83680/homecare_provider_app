import '../../domain/entities/service_request_entity.dart';

class ServiceRequestModel extends ServiceRequestEntity {
  ServiceRequestModel({
    required int id,
    DateTime? createdAt,
    String city = '',
    String region = '',
    String description = '',
    List<String> preferredQualifications = const [],
    String? scheduleType,
    String? preferredDate,
    String? preferredTime,
    List<String> flexibleScheduleDays = const [],
    List<String> flexibleTimeSlots = const [],
    String serviceType = '',
    String budgetType = '',
    String? fixedPriceOffer,
    String? budgetMinHourly,
    String? budgetMaxHourly,
    String status = 'open',
  }) : super(
    id: id,
    createdAt: createdAt,
    city: city,
    region: region,
    description: description,
    preferredQualifications: preferredQualifications,
    scheduleType: scheduleType,
    preferredDate: preferredDate,
    preferredTime: preferredTime,
    flexibleScheduleDays: flexibleScheduleDays,
    flexibleTimeSlots: flexibleTimeSlots,
    serviceType: serviceType,
    budgetType: budgetType,
    fixedPriceOffer: fixedPriceOffer,
    budgetMinHourly: budgetMinHourly,
    budgetMaxHourly: budgetMaxHourly,
    status: status,
  );

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    // helpers
    T? pick<T>(List keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) {
          try {
            return json[k] as T;
          } catch (_) {
            // try to coerce map->string, num->string, etc.
            final v = json[k];
            if (T == String && v != null) return v.toString() as T;
            if (T == int && v != null) {
              if (v is int) return v as T;
              if (v is num) return v.toInt() as T;
              return int.tryParse(v.toString()) as T?;
            }
          }
        }
      }
      return null;
    }

    List<String> pickListStrings(List keys) {
      final out = <String>[];
      for (final k in keys) {
        final v = json[k];
        if (v == null) continue;
        if (v is List) {
          out.addAll(
            v.map((e) => e?.toString() ?? '').where((s) => s.trim().isNotEmpty),
          );
        } else if (v is String) {
          // allow comma-separated
          out.addAll(
            v.split(',').map((e) => e.trim()).where((s) => s.isNotEmpty),
          );
        }
        if (out.isNotEmpty) break;
      }
      return out;
    }

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is DateTime) return v;
      return DateTime.tryParse(v.toString());
    }

    // id
    final id = pick<int>(['id', 'request_id']) ?? 0;

    // createdAt
    final createdAt = parseDate(pick(['createdAt', 'created_at', 'created', 'timestamp']));

    // location
    final city = pick<String>(['city', 'location_city']) ?? '';
    final region = pick<String>(['region', 'location_region', 'area']) ?? '';

    // description / note
    final description = pick<String>(['description', 'note', 'details', 'additional_info']) ?? '';

    // service
    final serviceType = pick<String>(['serviceType', 'service_type', 'service', 'category']) ?? '';

    // budget
    // budget_type: 'hourly' | 'fixed' | bool is_hourly
    final rawBudgetType = pick(['budgetType', 'budget_type', 'type']);
    String budgetType;
    if (rawBudgetType is String && rawBudgetType.isNotEmpty) {
      budgetType = rawBudgetType.toLowerCase();
    } else {
      final isHourly = pick(['is_hourly', 'hourly'])?.toString().toLowerCase() == 'true';
      budgetType = isHourly ? 'hourly' : 'fixed';
    }

    // hourly min/max
    // ✅ تم التعديل هنا: إضافة الحقول بالـ snake_case
    final minHourly = pick(['budget_min_hourly', 'budgetMinHourly', 'min_hourly_rate', 'hourly_min', 'min'])?.toString();
    final maxHourly = pick(['budget_max_hourly', 'budgetMaxHourly', 'max_hourly_rate', 'hourly_max', 'max'])?.toString();

    // fixed price
    final fixed = pick(['fixedPriceOffer', 'fixed_price_offer', 'fixed_price', 'price_fixed', 'fixed'])?.toString();

    // schedule
    final scheduleType = pick<String>(['scheduleType', 'schedule_type']) ?? 'flexible';

    final preferredDate = pick<String>(['preferredDate', 'specific_date']);
    final preferredTime = pick<String>(['preferredTime', 'specific_time', 'time_label']);

    // flexible: days/time slots
    // ✅ تم التعديل هنا: إضافة الحقول بالـ snake_case
    final days = pickListStrings(['flexible_schedule_days', 'flexibleScheduleDays', 'days', 'week_days', 'schedule_days']);
    final timeSlots = pickListStrings(['flexible_time_slots', 'flexibleTimeSlots', 'time', 'time_slots', 'time_windows']);

    // qualifications / required
    final requiredList = pickListStrings(['preferredQualifications', 'qualifications', 'required', 'requirements']);

    // status
    final status = pick<String>(['status', 'state']) ?? 'open';

    return ServiceRequestModel(
      id: id,
      createdAt: createdAt,
      city: city,
      region: region,
      description: description,
      preferredQualifications: requiredList,
      scheduleType: scheduleType,
      preferredDate: preferredDate,
      preferredTime: preferredTime,
      flexibleScheduleDays: days,
      flexibleTimeSlots: timeSlots,
      serviceType: serviceType,
      budgetType: budgetType,
      fixedPriceOffer: fixed,
      budgetMinHourly: minHourly,
      budgetMaxHourly: maxHourly,
      status: status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'created_at': createdAt?.toIso8601String(),
      'city': city,
      'region': region,
      'description': description,
      'preferred_qualifications': preferredQualifications,
      'schedule_type': scheduleType,
      'preferred_date': preferredDate,
      'preferred_time': preferredTime,
      'days': flexibleScheduleDays,
      'time_slots': flexibleTimeSlots,
      'service': serviceType,
      'budget_type': budgetType,
      'fixed_price_offer': fixedPriceOffer,
      'min_hourly_rate': budgetMinHourly,
      'max_hourly_rate': budgetMaxHourly,
      'status': status,
    };
  }
}