import 'package:homeprovider/features/available_requests/domain/entities/service_request_entity.dart';

extension ServiceRequestView on ServiceRequestEntity {
  String get displayTitle {
    final title = serviceType.trim();
    return title.isNotEmpty ? title : 'Request';
  }

  String get displayLocation {
    final cityName = city.trim();
    final regionName = region.trim();
    final parts = [cityName, regionName].where((e) => e.isNotEmpty).toList();
    return parts.isEmpty ? '—' : parts.join(', ');
  }

  String get displaySchedule {
    final t = (scheduleType ?? 'flexible').toLowerCase();
    if (t == 'specific') {
      final date = (preferredDate ?? '').trim();
      final time = (preferredTime ?? '').trim();
      final parts = <String>[];
      if (date.isNotEmpty) parts.add('Date: $date');
      if (time.isNotEmpty) parts.add('Time: $time');
      return parts.isEmpty ? '—' : parts.join('\n');
    } else {
      final days = (flexibleScheduleDays ?? []).join(', ');
      final times = (flexibleTimeSlots ?? []).join(', ');
      final buf = StringBuffer();
      if (days.isNotEmpty) buf.writeln('Days: $days');
      if (times.isNotEmpty) buf.write('Time: $times');
      final txt = buf.toString().trim();
      return txt.isEmpty ? '—' : txt;
    }
  }

  String get displayBudgetText {
    final type = (budgetType).toLowerCase();
    if (type == 'hourly') {
      final min = double.tryParse(budgetMinHourly ?? '') ?? 0;
      final max = double.tryParse(budgetMaxHourly ?? '') ?? 0;
      final left = '\$${min.toStringAsFixed(2)}';
      final right = max > 0 ? ' - \$${max.toStringAsFixed(2)} /hr' : ' /hr';
      return left + right;
    } else {
      final fixed = double.tryParse(fixedPriceOffer ?? '') ?? 0;
      return '\$${fixed.toStringAsFixed(2)} (Fixed)';
    }
  }

  bool get isNewRequest {
    final dt = createdAt;
    if (dt == null) return false;
    return DateTime.now().difference(dt).inHours < 24;
  }

  String get createdAgo {
    final dt = createdAt;
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }
}
