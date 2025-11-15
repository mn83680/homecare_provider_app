import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/available_requests_cubit.dart';
import '../../cubit/available_requests_state.dart';
import '../../domain/entities/service_request_entity.dart';
import 'request_card.dart';
import 'request_details_sheet.dart';

class ResultsList extends StatelessWidget {
  final ScrollController? controller;
  final Widget? header;
  final List<ServiceRequestEntity> requests;
  // للانسجام مع الصفحة (قد تحتاجهما لاحقًا للفلاتر الحيّة)
  final ValueListenable<String>? scheduleType;
  final ValueListenable<double>? minBudget;
  final int providerId;

  const ResultsList({
    super.key,
    this.controller,
    this.header,
    required this.requests,
    this.scheduleType,
    this.minBudget,
    required this.providerId,
  });

  @override
  Widget build(BuildContext context) {
    final hasHeader = header != null;
    final itemCount = requests.length + (hasHeader ? 1 : 0);

    if (requests.isEmpty) {
      return ListView(
        controller: controller,
        children: [
          if (hasHeader) header!,
          const SizedBox(height: 24),
          const Center(child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No requests'),
          )),
        ],
      );
    }

    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: itemCount,
      itemBuilder: (ctx, index) {
        if (hasHeader && index == 0) return header!;
        final realIndex = hasHeader ? index - 1 : index;
        final r = requests[realIndex];

        return RequestCard(
          request: r,
          onViewDetails: () {
            showModalBottomSheet(
              context: ctx,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (_) => RequestDetailsSheet(request: r),
            );
          },
          onCreateOffer: () {
            // TODO: استخدم providerId و r.id للتنقّل لصفحة إنشاء العرض
            // Navigator.pushNamed(context, '/create-offer', arguments: {'requestId': r.id, 'providerId': providerId});
          },
        );
      },
    );
  }
}
