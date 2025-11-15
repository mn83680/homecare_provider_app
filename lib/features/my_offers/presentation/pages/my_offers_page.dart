import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/my_offers_cubit.dart';
import '../../cubit/my_offers_state.dart';
import '../widgets/offer_card.dart';

class MyOffersPage extends StatefulWidget {
  const MyOffersPage({super.key});

  @override
  State<MyOffersPage> createState() => _MyOffersPageState();
}

class _MyOffersPageState extends State<MyOffersPage> {
  @override
  void initState() {
    super.initState();
    // تحميل العروض بعد أول فريم
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MyOffersCubit>().fetch(); // بدون باراميترات: page=1,limit=20 من داخل الكيوبت
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Offers')),
      body: BlocBuilder<MyOffersCubit, MyOffersState>(
        builder: (context, state) {
          if (state is MyOffersLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is MyOffersError) {
            return Center(child: Text(state.message));
          }
          if (state is MyOffersLoaded) {
            // 👈 هنا التغيير: نقرأ items بدل offers
            final List<dynamic> items = state.items;

            if (items.isEmpty) {
              return const Center(child: Text('لا توجد عروض حتى الآن'));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, i) => OfferCard(offer: items[i]),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
