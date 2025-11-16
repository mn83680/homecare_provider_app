import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// افترضت أن ملف الـ extensions موجود في المسار. عدّل المسار إذا كان مختلفاً
import 'package:homeprovider/features/available_requests/domain/entities/service_request_extensions.dart';

// --- 🔽 تم تصحيح هذه المسارات 🔽 ---
// (تأكد من أن هذا المسار يطابق هيكلة مشروعك)
// المسار يفترض أن ServicesCubit موجود في:
// lib/features/services_management/presentation/cubit/
// --- 🔼 نهاية التصحيح 🔼 ---

import '../../../services_management/cubit/services_cubit.dart';
import '../../../services_management/cubit/services_state.dart';
import '../../cubit/available_requests_cubit.dart';
import '../../cubit/available_requests_state.dart';
// استيراد الـ Entity والـ Extensions
import '../../domain/entities/service_request_entity.dart';

// --- 🔽 استيراد الـ Cubit الخاص بالمصادقة ---
import '../../../auth/cubit/auth_cubit.dart';

// --- 🔽 استيراد الصفحات الأخرى ---
import 'create_offer_page.dart';
import 'request_details_page.dart';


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
    // 1. جلب الطلبات
    _fetchInitial();

    // 2. جلب قائمة الخدمات للفلتر
    // (هذا السطر سيعمل الآن بعد تصحيح الـ import)
    context.read<ServicesCubit>().fetchServices();

    // 3. المستمع الخاص بالـ Paging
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
      _serviceType = 'All Services'; // القيمة الافتراضية
      _showNewOnly = false;
    });
    _fetchInitial();
  }

  // ————— دالة لترجمة أسماء الخدمات —————
  String _mapServiceCategory(String serviceApiName) {
    final name = serviceApiName.trim().toLowerCase();
    switch (name) {
    case 'plumbing':
    return 'Plumbing';
    case 'electricity':
    return 'Electricity';
      case 'painting':
    return 'Painting';
    case 'cleaning':
    return 'Cleaning';
    default:
    if (name.isEmpty) return '—';
    return name[0].toUpperCase() + name.substring(1);
    }
  }

  // ————— دوال معالجة الأزرار —————
  void _onViewDetails(ServiceRequestEntity request) {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RequestDetailsPage(
          request: request,
        ),
      ),
    );
  }

  void _onCreateOffer(ServiceRequestEntity request) {
    if (!mounted) return;
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      final int currentProviderId = authState.user.id;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CreateOfferPage(
            request: request,
            providerId: currentProviderId,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: You are not authenticated.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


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

            // هذا الـ Builder يراقب حالة `ServicesCubit`
            BlocBuilder<ServicesCubit, ServicesState>(
              builder: (context, servicesState) {
                // ... ويمرر الحالة إلى _FiltersCard
                return _FiltersCard(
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

                  // 🔽 تمرير الحالة الجديدة للـ Card
                  servicesState: servicesState,
                );
              },
            ),

            const SizedBox(height: 16),

            // هذا الـ Builder يراقب `AvailableRequestsCubit`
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
                      for (final r in list)
                        _RequestCard(
                          title: _mapServiceCategory(r.serviceType),
                          createdAgo: r.createdAgo,
                          isNew: r.isNewRequest,
                          service: _mapServiceCategory(r.serviceType),
                          location: r.displayLocation,
                          schedule: r.displaySchedule,
                          budgetText: r.displayBudgetText,
                          qualifications: (r.preferredQualifications ?? []).join(', '),
                          note: r.description.trim(),
                          onViewDetails: () => _onViewDetails(r),
                          onCreateOffer: () => _onCreateOffer(r),
                        ),
                      const SizedBox(height: 12),
                      // TODO: يجب إخفاء هذا الزر إذا كان _hasMore == false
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
    required this.servicesState, // استقبال حالة الخدمات
  });

  final double minBudget;
  final ValueChanged<double> onMinBudgetChanged;

  final String serviceType;
  final ValueChanged<String?>? onServiceTypeChanged;

  final bool showNewOnly;
  final ValueChanged<bool?>? onShowNewOnlyChanged;

  final VoidCallback onReset;
  final VoidCallback onApply;

  final ServicesState servicesState; // المتغير

  @override
  Widget build(BuildContext context) {
    // بناء قائمة الخدمات ديناميكياً
    List<DropdownMenuItem<String>> serviceItems = [
      const DropdownMenuItem(value: 'All Services', child: Text('All Services')),
    ];

    String? dropdownHint;
    bool isLoadingOrError = false;

    final state = servicesState; // للوصول الأسهل
    if (state is ServicesLoaded) {
      // بناء القائمة من الحالة
      serviceItems.addAll(
        state.services.map((service) => DropdownMenuItem(
          // 💡 نستخدم اسم الخدمة كقيمة
          value: service.name,
          child: Text(service.name),
        )),
      );
    } else if (state is ServicesLoading) {
      dropdownHint = 'Loading services...';
      isLoadingOrError = true;
    } else if (state is ServicesError) {
      dropdownHint = 'Error loading services';
      isLoadingOrError = true;
    }
    // --- 🔼 نهاية الإضافة ---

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

            // --- 🔽 تحديث Dropdown ---
            DropdownButtonFormField<String>(
              value: serviceType,
              onChanged: isLoadingOrError ? null : onServiceTypeChanged,
              items: serviceItems, // استخدام القائمة الديناميكية
              decoration: InputDecoration(
                hintText: dropdownHint, // إظهار رسالة التحميل/الخطأ
                filled: isLoadingOrError, // تلوين الخلفية
                fillColor: Colors.grey[100],
              ),
            ),
            // --- 🔼 نهاية الإضافة ---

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
// ... (لا يوجد تغييرات في الكود المتبقي)
class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.title,
    required this.createdAgo,
    required this.isNew,
    required this.service,
    required this.location,
    required this.schedule,
    required this.budgetText,
    required this.qualifications,
    required this.note,
    required this.onViewDetails,
    required this.onCreateOffer,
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
                onPressed: onViewDetails,
                child: const Text('View Details',
                    style: TextStyle(color: Color(0xFF5B4BDB))),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCreateOffer,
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