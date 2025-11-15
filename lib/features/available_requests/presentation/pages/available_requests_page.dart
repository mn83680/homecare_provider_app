import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/available_requests_cubit.dart';
import '../../cubit/available_requests_state.dart';

class AvailableRequestsPage extends StatefulWidget {
  const AvailableRequestsPage({super.key});

  @override
  State<AvailableRequestsPage> createState() => _AvailableRequestsPageState();
}

class _AvailableRequestsPageState extends State<AvailableRequestsPage> {
  // فلاتر الواجهة
  double _minBudget = 0;
  String _serviceType = 'All Services';
  bool _showNewOnly = false;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchInitial();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    const threshold = 200.0; // px قبل نهاية القائمة
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - threshold) {
      context.read<AvailableRequestsCubit>().loadMore();
    }
  }

  void _fetchInitial() {
    context.read<AvailableRequestsCubit>().fetchAvailableRequests(
      serviceType: _serviceType == 'All Services' ? null : _serviceType,
      showNewOnly: _showNewOnly,
      minBudget: _minBudget,
    );
  }

  void _resetFilters() {
    setState(() {
      _minBudget = 0;
      _serviceType = 'All Services';
      _showNewOnly = false;
    });
    _fetchInitial();
  }

  // ————— Helpers: تحويلات آمنة —————
  String _s(dynamic v) => (v == null) ? '' : v.toString();

  double _asDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  DateTime? _asDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  String _ago(dynamic createdAt) {
    final dt = _asDate(createdAt);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }

  bool _isNew(dynamic createdAt) {
    final dt = _asDate(createdAt);
    if (dt == null) return false;
    return DateTime.now().difference(dt).inHours < 24;
  }

  double _minOfRequest(dynamic r) {
    final type = _s(r?.budgetType).toLowerCase();
    if (type == 'hourly') {
      final min = _asDouble(r?.budgetMinHourly);
      final fixed = _asDouble(r?.fixedPriceOffer);
      return min > 0 ? min : fixed;
    }
    return _asDouble(r?.fixedPriceOffer);
  }

  String _budgetText(dynamic r) {
    final type = _s(r?.budgetType).toLowerCase();
    if (type == 'hourly') {
      final min = _asDouble(r?.budgetMinHourly);
      final max = _asDouble(r?.budgetMaxHourly);
      final left = '\$${min.toStringAsFixed(2)}';
      final right = max > 0 ? ' - \$${max.toStringAsFixed(2)} /hr' : ' /hr';
      return left + right;
    } else {
      final fixed = _asDouble(r?.fixedPriceOffer);
      return '\$${fixed.toStringAsFixed(2)} (Fixed)';
    }
  }

  String _location(dynamic r) {
    final city = _s(r?.city).trim();
    final region = _s(r?.region).trim();
    final parts = [city, region].where((e) => e.isNotEmpty).toList();
    return parts.isEmpty ? '—' : parts.join(', ');
  }

  String _slotWithRange(String slotRaw) {
    final s = slotRaw.trim().toLowerCase();
    if (s == 'morning') return 'Morning (8AM - 12PM)';
    if (s == 'afternoon') return 'Afternoon (12PM - 4PM)';
    if (s == 'evening') return 'Evening (4PM - 8PM)';
    if (s == 'night') return 'Night (8PM - 12AM)';
    return slotRaw; // كما هو لو لم يُعرف
  }

  String _schedule(dynamic r) {
    final t = _s(r?.scheduleType).isEmpty ? 'flexible' : _s(r?.scheduleType).toLowerCase();

    if (t == 'specific') {
      final date = _s(r?.preferredDate).trim();
      final time = _s(r?.preferredTime).trim();
      final parts = <String>[];
      if (date.isNotEmpty) parts.add('Date: $date');
      if (time.isNotEmpty) parts.add('Time: ${_slotWithRange(time)}');
      return parts.isEmpty ? '—' : parts.join('\n');
    } else {
      final daysList = ((r?.flexibleScheduleDays as List?) ?? [])
          .map((e) => _s(e))
          .where((e) => e.trim().isNotEmpty)
          .toList();

      final timeList = ((r?.flexibleTimeSlots as List?) ?? [])
          .map((e) => _slotWithRange(_s(e)))
          .where((e) => e.trim().isNotEmpty)
          .toList();

      final days = daysList.join(', ');
      final times = timeList.join(', ');

      final buf = StringBuffer();
      if (days.isNotEmpty) buf.writeln('Days: $days');
      if (times.isNotEmpty) buf.write('Time: $times');

      final txt = buf.toString().trim();
      return txt.isEmpty ? '—' : txt;
    }
  }

  String _service(dynamic r) {
    final s = _s(r?.serviceType).trim();
    return s.isEmpty ? '—' : s;
  }

  String _qualifications(dynamic r) {
    final list = ((r?.preferredQualifications as List?) ?? [])
        .map((e) => _s(e))
        .where((e) => e.isNotEmpty)
        .toList();
    return list.isEmpty ? '' : list.join(', ');
  }

  String _note(dynamic r) => _s(r?.description).trim();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filter Requests')),
      body: RefreshIndicator(
        onRefresh: () async => _fetchInitial(),
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          children: [
            _FiltersCard(
              minBudget: _minBudget,
              onMinBudgetChanged: (v) => setState(() => _minBudget = v),
              serviceType: _serviceType,
              onServiceTypeChanged: (v) =>
                  setState(() => _serviceType = v ?? _serviceType),
              showNewOnly: _showNewOnly,
              onShowNewOnlyChanged: (v) =>
                  setState(() => _showNewOnly = v ?? _showNewOnly),
              onApply: _fetchInitial,
              onReset: _resetFilters,
            ),
            const SizedBox(height: 16),
            BlocBuilder<AvailableRequestsCubit, AvailableRequestsState>(
              builder: (context, state) {
                if (state is AvailableRequestsInitial ||
                    state is AvailableRequestsLoading) {
                  return const _LoadingList();
                }

                if (state is AvailableRequestsError) {
                  return _ErrorBox(
                    message: state.message,
                    onRetry: _fetchInitial,
                  );
                }

                if (state is AvailableRequestsLoaded) {
                  final list = state.requests.cast<dynamic>();

                  // فلترة الـ budget على العميل
                  final filtered =
                  list.where((r) => _minOfRequest(r) >= _minBudget).toList();

                  if (filtered.isEmpty) {
                    return const _EmptyBox(
                      title: 'No requests match your filters',
                      subtitle:
                      'Try resetting filters or lowering the minimum budget.',
                    );
                  }

                  return Column(
                    children: [
                      for (final r in filtered)
                        _RequestCard(
                          // العنوان = الخدمة إذا متوفرة
                          title: _service(r) == '—' ? 'Request' : _service(r),
                          createdAgo: _ago(r?.createdAt),
                          isNew: _isNew(r?.createdAt),

                          // الحقول المطلوبة كلها من الـ API
                          service: _service(r),
                          location: _location(r),
                          schedule: _schedule(r),
                          budgetText: _budgetText(r),
                          qualifications: _qualifications(r),
                          note: _note(r),
                        ),
                      const SizedBox(height: 12),
                      Center(
                        child: OutlinedButton(
                          onPressed: () =>
                              context.read<AvailableRequestsCubit>().loadMore(),
                          child: const Text('Load more'),
                        ),
                      ),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// ————————— Filters —————————
class _FiltersCard extends StatelessWidget {
  const _FiltersCard({
    required this.minBudget,
    required this.onMinBudgetChanged,
    required this.serviceType,
    required this.onServiceTypeChanged,
    required this.showNewOnly,
    required this.onShowNewOnlyChanged,
    required this.onReset,
    required this.onApply,
  });

  final double minBudget;
  final ValueChanged<double> onMinBudgetChanged;

  final String serviceType;
  final ValueChanged<String?>? onServiceTypeChanged;

  final bool showNewOnly;
  final ValueChanged<bool?>? onShowNewOnlyChanged;

  final VoidCallback onReset;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Service Type'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: serviceType,
              onChanged: onServiceTypeChanged,
              items: const [
                'All Services',
                'plumbing',
                'electricity',
                'painting',
                'cleaning',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            ),
            const SizedBox(height: 16),
            const _Label('Minimum Budget'),
            Slider(
              min: 0,
              max: 200,
              divisions: 200,
              value: minBudget,
              label: '\$${minBudget.toStringAsFixed(0)}+',
              onChanged: onMinBudgetChanged,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '\$${minBudget.toStringAsFixed(0)}+',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFF5B4BDB)),
              ),
            ),
            Row(
              children: [
                Checkbox(
                  value: showNewOnly,
                  onChanged: onShowNewOnlyChanged,
                ),
                const Text('Show new requests only'),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReset,
                    child: const Text('Reset Filters'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApply,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// —————————— Request Card ——————————
class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.title,
    required this.createdAgo,
    required this.isNew,
    required this.service,        // Service من الـ API
    required this.location,
    required this.schedule,
    required this.budgetText,     // Budget من الـ API
    required this.qualifications,
    required this.note,
  });

  final String title;
  final String createdAgo;
  final bool isNew;

  final String service;
  final String location;
  final String schedule;

  final String budgetText;
  final String qualifications;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 18)),
                const SizedBox(width: 8),
                if (isNew)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7FBF2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                          color: Color(0xFF0E9F6E),
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                const Spacer(),
                Text(createdAgo,
                    style:
                    TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 20),

            _Field('Service:', service),
            const SizedBox(height: 12),

            _Field('Location:', location),
            const SizedBox(height: 12),

            _Field('Schedule:', schedule),
            const SizedBox(height: 12),

            _Field('Budget:', budgetText,
                valueStyle: const TextStyle(
                    color: Color(0xFF0E9F6E), fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),

            if (qualifications.isNotEmpty) _Field('Required:', qualifications),
            if (qualifications.isNotEmpty) const SizedBox(height: 16),

            if (note.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F7FB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(note),
              ),
            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () {},
                child: const Text('View Details',
                    style: TextStyle(color: Color(0xFF5B4BDB))),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BDB),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Create Offer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ———— UI helpers ————
class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
            (i) => Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            height: 160,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.centerLeft,
            child: const LinearProgressIndicator(),
          ),
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700));
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.valueStyle});
  final String label;
  final String value;
  final TextStyle? valueStyle;
  @override
  Widget build(BuildContext context) {
    final grey = Colors.grey.shade800;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: grey, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(value, style: valueStyle),
      ],
    );
  }
}
