import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:homeprovider/features/available_requests/domain/entities/service_request_extensions.dart';
import 'package:homeprovider/features/available_requests/domain/entities/service_request_entity.dart';

import '../../cubit/request_details_cubit.dart';
import '../../cubit/request_details_state.dart';
import '../../domain/repositories/offers_repository.dart';

class RequestDetailsPage extends StatelessWidget {
  // 🔽 نستقبل الطلب من الصفحة السابقة
  final ServiceRequestEntity request;
  const RequestDetailsPage({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    // 🔽 إنشاء الـ Cubit وتزويده للصفحة
    return BlocProvider<RequestDetailsCubit>(
      create: (context) => RequestDetailsCubit(
        context.read<OffersRepository>(),
      )..fetchOffers(request.id), // 🚀 جلب العروض فور فتح الصفحة
      child: Scaffold(
        appBar: AppBar(
          title: Text('Request #${request.id}'),
          // TODO: إضافة زر "View Your Offer" في الـ AppBar كما في الصورة
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 🔽 بطاقة معلومات العميل
              _ClientInfoCard(request: request),
              const SizedBox(height: 16),
              // 🔽 بطاقة تفاصيل الطلب
              _RequestDetailsCard(request: request),
              const SizedBox(height: 16),
              // 🔽 بطاقة الميزانية
              _BudgetCard(request: request),
              const SizedBox(height: 16),
              // 🔽 بطاقة الجدول الزمني
              _ScheduleCard(request: request),
              const SizedBox(height: 16),
              // 🔽 بطاقة العروض المقدمة (من الـ Cubit)
              _OffersCard(request: request),

              // 🔽 بطاقة الأزرار (Actions)
              // (يمكنك دمجها مع _OffersCard)
            ],
          ),
        ),
      ),
    );
  }
}

// ————— البطاقات المساعدة —————

// 1. بطاقة معلومات العميل
class _ClientInfoCard extends StatelessWidget {
  final ServiceRequestEntity request;
  const _ClientInfoCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Client Information',
      child: Column(
        children: [
          // TODO: (هام)
          // الصورة تظهر الاسم والإيميل، لكن ServiceRequestEntity
          // لا تحتوي عليها حالياً. يجب تعديل الـ Entity والـ API
          // لإضافتها. سنعرض رقم الهاتف فقط (الموجود في الـ Entity).

          _InfoRow(label: 'Name', value: 'mm mm'), // <-- بيانات وهمية
          _InfoRow(label: 'Email', value: 'h@gmail.com'), // <-- بيانات وهمية
          _InfoRow(label: 'Phone', value: request.phoneNumber ?? 'Not provided'),
        ],
      ),
    );
  }
}

// 2. بطاقة تفاصيل الطلب
class _RequestDetailsCard extends StatelessWidget {
  final ServiceRequestEntity request;
  const _RequestDetailsCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Request Details',
      child: Column(
        children: [
          _InfoRow(label: 'Service', value: request.serviceType),
          _InfoRow(label: 'Location', value: request.displayLocation), // ⭐️
          _InfoRow(label: 'Created', value: request.createdAgo), // ⭐️
        ],
      ),
    );
  }
}

// 3. بطاقة الميزانية
class _BudgetCard extends StatelessWidget {
  final ServiceRequestEntity request;
  const _BudgetCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Budget',
      child: Column(
        children: [
          _InfoRow(label: 'Budget', value: request.displayBudgetText), // ⭐️
        ],
      ),
    );
  }
}

// 4. بطاقة الجدول الزمني
class _ScheduleCard extends StatelessWidget {
  final ServiceRequestEntity request;
  const _ScheduleCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Schedule',
      // ⭐️ نستخدم displaySchedule من الـ Extension
      child: Text(request.displaySchedule),
    );
  }
}

// 5. بطاقة العروض (التي يتم جلبها)
class _OffersCard extends StatelessWidget {
  final ServiceRequestEntity request;
  const _OffersCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      title: 'Submitted Offers',
      child: BlocBuilder<RequestDetailsCubit, RequestDetailsState>(
        builder: (context, state) {
          if (state is RequestDetailsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is RequestDetailsError) {
            return Center(child: Text(state.message, style: TextStyle(color: Colors.red)));
          }
          if (state is RequestDetailsLoaded) {
            if (state.offers.isEmpty) {
              return const Center(child: Text('No offers have been submitted for this request yet.'));
            }

            // TODO:
            // 1. اعرض كرت "Actions" (كما في الصورة) إذا كان
            //    أحد العروض في state.offers يطابق providerId الحالي.

            // 2. عرض قائمة العروض
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.offers.length,
              itemBuilder: (context, index) {
                final offer = state.offers[index];
                return Card(
                  elevation: 0,
                  child: ListTile(
                    title: Text('Offer by Provider #${offer.providerId}'),
                    subtitle: Text('Price: \$${offer.price}'),
                    // TODO: إضافة باقي تفاصيل العرض
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}


// ————— أدوات مساعدة للواجهة (للتصميم) —————

/// كرت أزرق (مثل الصورة)
class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الهيدر الأزرق
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade400, // لون مشابه للصورة
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          // المحتوى
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// سطر لعرض (Label: Value)
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}