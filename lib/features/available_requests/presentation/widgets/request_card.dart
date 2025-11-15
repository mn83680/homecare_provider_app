import 'package:flutter/material.dart';
import '../../domain/entities/service_request_entity.dart';

class RequestCard extends StatelessWidget {
  final ServiceRequestEntity request;
  final VoidCallback onViewDetails;
  final VoidCallback onCreateOffer;

  const RequestCard({
    super.key,
    required this.request,
    required this.onViewDetails,
    required this.onCreateOffer,
  });

  String get location => '${request.city}, ${request.region}';

  String get schedule {
    if (request.scheduleType == 'specific') {
      final day = request.preferredDate != null ? 'Days: ${request.preferredDate}' : '';
      final time = request.preferredTime != null ? 'Time: ${request.preferredTime}' : '';
      return [day, time].where((e) => e.isNotEmpty).join('\n');
    }
    final days = (request.flexibleScheduleDays?.isNotEmpty ?? false)
        ? 'Days: ${request.flexibleScheduleDays!.join(", ")}'
        : null;
    final times = (request.flexibleTimeSlots?.isNotEmpty ?? false)
        ? 'Time: ${request.flexibleTimeSlots!.join(", ")}'
        : null;
    return [days, times].whereType<String>().join('\n');
  }

  TextSpan _budgetSpan(BuildContext ctx) {
    if (request.budgetType.toLowerCase() == 'fixed') {
      final v = request.fixedPriceOffer ?? '0.00';
      return TextSpan(
          text: '\$$v (Fixed)',
          style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w600));
    }
    final min = request.budgetMinHourly ?? '0.00';
    final max = request.budgetMaxHourly ?? min;
    return TextSpan(
      text: '\$$min - \$$max /hr',
      style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w600),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(request.serviceType,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                Text(
                  request.createdAt != null ? _ago(request.createdAt!) : '',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              runSpacing: 8,
              spacing: 24,
              children: [
                _kv('Location:', location),
                _kv('Schedule:', schedule),
                _kvRich('Budget:', _budgetSpan(context)),
                _kv('Required:', (request.preferredQualifications ?? []).join(', ')),
              ],
            ),
            const SizedBox(height: 12),
            if (request.description.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(request.description),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: onViewDetails, child: const Text('View Details')),
                ElevatedButton(onPressed: onCreateOffer, child: const Text('Create Offer')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _kv(String k, String v) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(k, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(width: 6),
      SizedBox(width: 220, child: Text(v)),
    ],
  );

  static Widget _kvRich(String k, TextSpan span) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(k, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(width: 6),
      RichText(text: span),
    ],
  );

  static String _ago(DateTime dt) {
    final d = DateTime.now().difference(dt).inDays;
    if (d >= 1) return '$d days ago';
    final h = DateTime.now().difference(dt).inHours;
    if (h >= 1) return '$h hours ago';
    final m = DateTime.now().difference(dt).inMinutes;
    return '$m minutes ago';
  }
}
