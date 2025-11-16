import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// افترضت أن ملف الـ extensions موجود في المسار. عدّل المسار إذا كان مختلفاً
import 'package:homeprovider/features/available_requests/domain/entities/service_request_extensions.dart';

import '../../cubit/available_requests_cubit.dart';
import '../../cubit/available_requests_state.dart';
// استيراد الـ Entity والـ Extensions
import '../../domain/entities/service_request_entity.dart';

// --- 🔽 الإضافة 1: استيراد صفحة إنشاء العرض ---
// (تأكد من صحة هذا المسار بناءً على هيكلة مشروعك)
import 'create_offer_page.dart';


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

  // ————— دالة لترجمة أسماء الخدمات —————
  // كما طلبت، لترجمة ما يأتي من الـ API
  String _mapServiceCategory(String serviceApiName) {
    final name = serviceApiName.trim().toLowerCase();
    // يمكنك توسيع هذه القائمة بناءً على ما يأتيك من الـ API
    switch (name) {
      case 'plumbing':
        return 'Plumbing'; // سباكة
      case 'electricity':
        return 'Electricity'; // كهرباء
      case 'painting':
        return 'Painting'; // دهان
      case 'cleaning':
        return 'Cleaning'; // تنظيف
      case 'service_1': // مثال
        return 'Plumbing';
      case 'service_2': // مثال
        return 'Electricity';
    // ... إلخ
      default:
      // إذا كان الاسم غير معروف، أعده كما هو مع تنسيق
        if (name.isEmpty) return '—';
        // تحويل أول حرف إلى كبير
        return name[0].toUpperCase() + name.substring(1);
    }
  }

  // ————— دوال معالجة الأزرار —————
  void _onViewDetails(ServiceRequestEntity request) {
    // TODO: إضافة منطق الانتقال إلى صفحة التفاصيل
    // يمكنك استخدام: Navigator.push(...)
    print('View Details for: ${request.id}');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('TODO: View Details for ${request.id}')),
    );
  }

  // --- 🔽 الإضافة 2: تعديل دالة _onCreateOffer ---
  void _onCreateOffer(ServiceRequestEntity request) {
    // TODO: (هام جداً)
    // يجب جلب ID مقدم الخدمة (المستخدم الحالي) من حالة المصادقة
    // (Auth Cubit / Bloc / Provider).
    // مثال:
    // final int currentProviderId = context.read<AuthCubit>().state.user.id;

    // 🚨 (مؤقت للشرح) استخدم ID وهمي. يجب استبدال هذا السطر.
    const int currentProviderId = 1;

    // التأكد من أن الـ context ما زال متاحاً قبل عملية التنقل
    if (!mounted) return;

    // الانتقال إلى صفحة إنشاء العرض وتمرير البيانات المطلوبة
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateOfferPage(
          request: request,        // 1. تمرير الطلب الذي ضغط عليه المستخدم
          providerId: currentProviderId, // 2. تمرير ID مقدم الخدمة الحالي
        ),
      ),
    );
  }
  // --- 🔼 نهاية التعديل ---


  // ————— تم حذف جميع الدوال المساعدة —————
  // تم حذف: _s, _asDouble, _asDate, _ago, _isNew, _minOfRequest
  // _budgetText, _location, _slotWithRange, _schedule, _service
  // _qualifications, _note
  // ... لأننا سنستخدم الـ extensions بدلاً منها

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
                  // ✅ لا نستخدم .cast<dynamic>()
                  // ✅ القائمة (state.requests) مفلترة مسبقاً من الـ Cubit
                  final List<ServiceRequestEntity> list = state.requests;

                  if (list.isEmpty) {
                    return const _EmptyBox(
                      title: 'No requests match your filters',
                      subtitle:
                      'Try resetting filters or lowering the minimum budget.',
                    );
                  }

                  return Column(
                    children: [
                      // ✅ نستخدم (final r) من نوع ServiceRequestEntity
                      for (final r in list)
                        _RequestCard(
                          // ✅ نستخدم الدالة الجديدة لترجمة الاسم
                          title: _mapServiceCategory(r.serviceType),

                          // ✅ نستخدم دوال الـ extension
                          createdAgo: r.createdAgo,
                          isNew: r.isNewRequest,

                          // ✅ نمرر البيانات باستخدام الـ extensions
                          service: _mapServiceCategory(r.serviceType),
                          location: r.displayLocation,
                          schedule: r.displaySchedule,
                          budgetText: r.displayBudgetText,
                          // ✅ Qualifications من الـ entity مباشرة
                          qualifications: (r.preferredQualifications ?? []).join(', '),
                          // ✅ Note (الوصف) من الـ entity مباشرة
                          note: r.description.trim(),

                          // تمرير الدوال لمعالجة الضغط
                          onViewDetails: () => _onViewDetails(r),
                          onCreateOffer: () => _onCreateOffer(r),
                        ),
                      const SizedBox(height: 12),
                      // TODO: يجب إخفاء هذا الزر إذا كان _hasMore == false
                      // (تحتاج لتمرير _hasMore من الـ Cubit إلى الـ state)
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
              // TODO: هذه القائمة يجب أن تأتي من ملف الخدمات (Services)
              // وليس ثابتة هنا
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
// تم إضافة دوال الضغط هنا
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
    required this.onViewDetails, // الإضافة
    required this.onCreateOffer, // الإضافة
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

  // الإضافة
  final VoidCallback onViewDetails;
  final VoidCallback onCreateOffer;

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

            // ✅ البيانات ستظهر هنا الآن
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
                onPressed: onViewDetails, // التعديل لاستخدام الدالة الممررة
                child: const Text('View Details',
                    style: TextStyle(color: Color(0xFF5B4BDB))),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCreateOffer, // التعديل لاستخدام الدالة الممررة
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