import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../home/widgets/nav_bar_widget.dart';
import '../../../provider_settings/presentation/provider_settings_page.dart';
import '../../cubit/my_offers_cubit.dart';
import '../../domain/entities/offer_entity.dart';
import '../../domain/usecases/get_my_offers.dart';

class MyOffersPage extends StatelessWidget {
  const MyOffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MyOffersCubit(
        getMyOffersUseCase: context.read<GetMyOffersUseCase>(),
      )..fetchOffers(),
      child: const _MyOffersView(),
    );
  }
}

class _MyOffersView extends StatefulWidget {
  const _MyOffersView();

  @override
  State<_MyOffersView> createState() => _MyOffersViewState();
}

class _MyOffersViewState extends State<_MyOffersView> {
  int _selectedIndex = 0;
  final List<String> _filters = const ['all', 'pending', 'accepted', 'rejected'];

  void _onFilterTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    context.read<MyOffersCubit>().fetchOffers(status: _filters[index]);
  }

  @override
  Widget build(BuildContext context) {
    final isTabletView = MediaQuery.of(context).size.width >= tabletBreakpoint;

    return Scaffold(
      body: SafeArea(
        child: ColoredBox(
          color: Colors.white,
          child: Column(
            children: [
              NavBar(isTablet: isTabletView),

              // الفلاتر
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildFilterChips(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // المحتوى
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Row(
      children: List.generate(_filters.length, (index) {
        final isSelected = _selectedIndex == index;
        final filterName =
            _filters[index][0].toUpperCase() + _filters[index].substring(1);

        return Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: ChoiceChip(
            label: Text(filterName),
            selected: isSelected,
            onSelected: (_) => _onFilterTapped(index),
            backgroundColor: Colors.grey[200],
            selectedColor: const Color(0xFFE0E7FF),
            labelStyle: TextStyle(
              color: isSelected ? const Color(0xFF4F46E5) : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: isSelected ? const Color(0xFF4F46E5) : Colors.grey[300]!,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<MyOffersCubit, MyOffersState>(
      builder: (context, state) {
        if (state is MyOffersLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is MyOffersError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        if (state is MyOffersEmpty) {
          return _buildEmptyState();
        }
        if (state is MyOffersLoaded) {
          return ListView.builder(
            itemCount: state.offers.length,
            itemBuilder: (context, index) {
              return _OfferCard(offer: state.offers[index]);
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.file_copy_outlined, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No offers found.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final OfferEntity offer;
  const _OfferCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(offer.status);
    final formattedDate = DateFormat('MMM d, yyyy').format(offer.availableDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  offer.serviceType ?? 'Service Offer',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    offer.status[0].toUpperCase() + offer.status.substring(1),
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.calendar_today_outlined, 'Available Date', formattedDate),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.price_change_outlined, 'Price', '\$${offer.price}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: Colors.grey[700])),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
