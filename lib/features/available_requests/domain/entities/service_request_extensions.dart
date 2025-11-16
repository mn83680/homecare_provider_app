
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

  // ✅ دالة مساعدة لترجمة الأوقات
  String _translateSlot(String slotRaw) {
    final s = slotRaw.trim().toLowerCase();
    if (s == 'morning') return 'Morning (8AM - 12PM)';
    if (s == 'afternoon') return 'Afternoon (12PM - 4PM)';
    if (s == 'evening') return 'Evening (4PM - 8PM)';
    if (s == 'night') return 'Night (8PM - 12AM)';
    return slotRaw; // كما هو لو لم يُعرف
  }

  String get displaySchedule {
    final t = (scheduleType ?? 'flexible').toLowerCase();
    if (t == 'specific') {
      final date = (preferredDate ?? '').trim();
      final time = (preferredTime ?? '').trim();
      final parts = <String>[];
      if (date.isNotEmpty) parts.add('Date: $date');
      // ✅ استخدام الدالة المساعدة هنا أيضاً
      if (time.isNotEmpty) parts.add('Time: ${_translateSlot(time)}');
      return parts.isEmpty ? '—' : parts.join('\n');
    } else {
      // ✅ استخدام الدالة المساعدة هنا
      final days = (flexibleScheduleDays ?? []).join(', ');
      final times = (flexibleTimeSlots ?? [])
          .map(_translateSlot) // تطبيق الترجمة على كل عنصر
          .join(', ');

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

      // ✅ معالجة حالة 0
      if (min <= 0 && max <= 0) return '0';

      final left = '\$${min.toStringAsFixed(2)}';
      final right = max > 0 ? ' - \$${max.toStringAsFixed(2)} /hr' : ' /hr';
      return left + right;
    } else {
      final fixed = double.tryParse(fixedPriceOffer ?? '') ?? 0;

      // ✅ معالجة حالة 0
      if (fixed <= 0) return '—';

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