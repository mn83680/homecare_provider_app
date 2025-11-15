import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// بطاقة عرض مرنة: تعمل مع Map<String, dynamic> أو كائن له getters
class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer});
  final dynamic offer;

  Map<String, dynamic>? _asMap() {
    if (offer is Map<String, dynamic>) return offer as Map<String, dynamic>;
    try {
      final m = (offer as dynamic).toJson?.call();
      if (m is Map<String, dynamic>) return m.cast<String, dynamic>();
    } catch (_) {}
    return null;
  }

  T? _getField<T>(List<String> names) {
    // من الخريطة
    final m = _asMap();
    if (m != null) {
      for (final k in names) {
        if (m.containsKey(k) && m[k] != null) {
          final v = m[k];
          if (v is T) return v;
          // تحويل بسيط
          try {
            if (T == String && v != null) return v.toString() as T;
          } catch (_) {}
          return v as T?;
        }
      }
    }
    // من getters معروفة
    try {
      final o = offer as dynamic;
      for (final k in names) {
        switch (k) {
          case 'status':
            return (o.status) as T?;
          case 'serviceType':
          case 'service_type':
            return (o.serviceType ?? o.service_type) as T?;
          case 'price':
          case 'amount':
            return (o.price ?? o.amount) as T?;
          case 'estimatedDuration':
          case 'duration':
          case 'estimated_duration':
            return (o.estimatedDuration ?? o.duration ?? o.estimated_duration) as T?;
          case 'availableDate':
          case 'available_date':
            return (o.availableDate ?? o.available_date) as T?;
          case 'availableTime':
          case 'available_time':
            return (o.availableTime ?? o.available_time) as T?;
          case 'description':
            return (o.description) as T?;
          case 'materials':
            return (o.materials) as T?;
          case 'createdAt':
            return (o.createdAt) as T?;
        }
      }
    } catch (_) {}
    return null;
  }

  double _asDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  double _asHours(dynamic v) => _asDouble(v);

  DateTime? _asDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  @override
  Widget build(BuildContext context) {
    final status = (_getField<String>(['status']) ?? '').toLowerCase();
    final serviceType = (_getField<String>(['serviceType', 'service_type']) ?? '').toString();
    final price = _asDouble(_getField(['price', 'amount']));
    final durationHours = _asHours(_getField(['estimatedDuration', 'duration', 'estimated_duration']));
    final availableDate = _asDate(_getField(['availableDate', 'available_date']));
    final availableTimeStr = (_getField<String>(['availableTime', 'available_time']) ?? '').toString();
    final description = (_getField<String>(['description']) ?? '').trim();
    final materials = (_getField<String>(['materials']) ?? '').trim();

    final expiresAt = availableDate != null ? availableDate.add(const Duration(days: 7)) : null;

    final money = NumberFormat.currency(symbol: '\$');
    final dateFmt = DateFormat('MMMM d, y');

    final availableStr = availableDate != null
        ? '${dateFmt.format(availableDate)}${availableTimeStr.isNotEmpty ? ' at $availableTimeStr' : ''}'
        : (availableTimeStr.isNotEmpty ? availableTimeStr : '—');

    Color statusColor() {
      switch (status) {
        case 'completed':
        case 'accepted':
          return const Color(0xFF22C55E);
        case 'pending':
          return const Color(0xFFF59E0B);
        case 'rejected':
          return const Color(0xFFEF4444);
        default:
          return const Color(0xFF6B7280);
      }
    }

    String statusText() {
      switch (status) {
        case 'completed':
          return 'Completed';
        case 'accepted':
          return 'Accepted';
        case 'pending':
          return 'Pending';
        case 'rejected':
          return 'Rejected';
        default:
          return status.isEmpty ? '—' : status;
      }
    }

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor().withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: statusColor().withOpacity(0.3)),
                  ),
                  child: Text(
                    statusText(),
                    style: TextStyle(
                      color: statusColor(),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  serviceType.isNotEmpty ? serviceType : '—',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _kvRow('Price:', money.format(price)),
            const SizedBox(height: 8),
            _kvRow('Duration:', '${durationHours.toStringAsFixed(2)} hours'),
            const SizedBox(height: 8),
            _kvRow('Available:', availableStr),
            const SizedBox(height: 12),

            if (description.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(description, textAlign: TextAlign.start, style: const TextStyle(height: 1.4)),
              ),
              const SizedBox(height: 12),
            ],

            if (materials.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Materials:',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F7FB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Text(materials, style: const TextStyle(height: 1.4)),
              ),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // TODO: اربطه بتفاصيل الطلب
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('View Request is not wired yet.')),
                      );
                    },
                    child: const Text('View Request'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: statusText() == 'Completed'
                          ? const Color(0xFF22C55E)
                          : Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {},
                    icon: const Icon(Icons.check_circle),
                    label: Text(statusText() == 'Completed' ? 'Completed' : statusText()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (expiresAt != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  'Expires: ${DateFormat('MMMM d, y').format(expiresAt)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF9A3412), fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kvRow(String k, String v) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 86,
          child: Text(k,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              )),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w500))),
      ],
    );
  }
}
