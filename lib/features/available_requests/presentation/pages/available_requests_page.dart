// lib/features/available_requests/presentation/pages/available_requests_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/available_requests_cubit.dart';
import '../../cubit/available_requests_state.dart';
import '../../domain/entities/service_request_entity.dart';

class AvailableRequestsPage extends StatefulWidget {
  const AvailableRequestsPage({super.key});

  @override
  State<AvailableRequestsPage> createState() => _AvailableRequestsPageState();
}

class _AvailableRequestsPageState extends State<AvailableRequestsPage> {
  @override
  void initState() {
    super.initState();
    // جلب البيانات عند فتح الصفحة لأول مرة (الصفحة 1)
    context.read<AvailableRequestsCubit>().fetchAvailableRequests(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Service Requests'),
        centerTitle: true,
      ),
      body: BlocBuilder<AvailableRequestsCubit, AvailableRequestsState>(
        builder: (context, state) {
          if (state is AvailableRequestsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AvailableRequestsLoaded) {
            if (state.requests.isEmpty) {
              return const Center(child: Text('No available requests at the moment.'));
            }
            return RefreshIndicator(
              onRefresh: () async {
                // تحديث البيانات (الصفحة 1)
                context.read<AvailableRequestsCubit>().fetchAvailableRequests(page: 1);
              },
              child: ListView.builder(
                itemCount: state.requests.length,
                itemBuilder: (context, index) {
                  final request = state.requests[index];
                  return ServiceRequestCard(request: request);
                },
              ),
            );
          } else if (state is AvailableRequestsError) {
            return Center(
              child: Text(
                'Failed to load requests: ${state.message}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          return const Center(child: Text('Please wait...'));
        },
      ),
    );
  }
}

class ServiceRequestCard extends StatelessWidget {
  final ServiceRequestEntity request;

  const ServiceRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.serviceType,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              request.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${request.city}, ${request.region}'),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status: ${request.status}',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Implement navigation to "Submit Offer Page"
                    // Navigator.push(context, MaterialPageRoute(builder: (_) => SubmitOfferPage(requestId: request.id)));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Submit offer for request ID: ${request.id}')),
                    );
                  },
                  child: const Text('Submit Offer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}