import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:homeprovider/features/available_requests/domain/entities/service_request_extensions.dart';

// ⭐️ تم حذف الـ imports الخاصة بـ:
// import '../../../../core/ApiClient.dart';
// import '../../../../core/auth_client.dart';
// import '../../data/datasources/offers_remote_data_source.dart';
// import '../../data/repositories/offers_repository_impl.dart';

import '../../cubit/create_offer_cubit.dart';
import '../../cubit/create_offer_state.dart';
import '../../domain/entities/service_request_entity.dart';
import '../../domain/repositories/offers_repository.dart';


class CreateOfferPage extends StatefulWidget {
  final ServiceRequestEntity request;
  final int providerId;
  const CreateOfferPage({super.key, required this.request, required this.providerId});

  @override
  State<CreateOfferPage> createState() => _CreateOfferPageState();
}

class _CreateOfferPageState extends State<CreateOfferPage> {
  final _formKey = GlobalKey<FormState>();
  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _materialsCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _agree = false;

  @override
  void dispose() {
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _materialsCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return "$y-$m-$day";
  }

  String _fmtTime(TimeOfDay? t) {
    if (t == null) return '';
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return "$h:$m:00"; // HH:mm:ss
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

    // ⭐️ تم حذف RepositoryProvider
    // الصفحة الآن تفترض أن OffersRepository موجود مسبقاً
    return BlocProvider<CreateOfferCubit>(
      // ⭐️ أصبح يقرأ الـ Repository من الـ context مباشرة
      create: (ctx) => CreateOfferCubit(ctx.read<OffersRepository>()),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black,
          title: const Text('Create Offer', style: TextStyle(color: Colors.black)),
        ),
        body: BlocConsumer<CreateOfferCubit, CreateOfferState>(
          listener: (context, state) {
            if (state is CreateOfferError) {
              ScaffoldMessenger.of(context)
              // ⭐️ تحسين رسالة الخطأ
                  .showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ));
            }
            if (state is CreateOfferSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Offer submitted successfully'),
                    backgroundColor: Colors.green,
                  ));
              // ⭐️ إرجاع العرض الذي تم إنشاؤه للصفحة السابقة
              Navigator.of(context).pop(state.offer);
            }
          },
          builder: (context, state) {
            final loading = state is CreateOfferSubmitting;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Request Summary',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          Row(children: [
                            const Icon(Icons.location_on_outlined, size: 18),
                            const SizedBox(width: 8),
                            // ⭐️ استخدام extension
                            Text(request.displayLocation),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.event_outlined, size: 18),
                            const SizedBox(width: 8),
                            // ⭐️ استخدام extension
                            Expanded(child: Text(request.displaySchedule)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.attach_money, size: 18),
                            const SizedBox(width: 8),
                            // ⭐️ استخدام extension
                            Text(request.displayBudgetText),
                          ]),
                          const SizedBox(height: 8),
                          Text(request.description,
                            // ⭐️ جعل الوصف يظهر من اليسار لليمين
                            // textDirection: TextDirection.rtl
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Form
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pricing and Duration',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        TextFormField(
                            controller: _priceCtrl,
                            keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Your Price (\$) *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              if (double.tryParse(v) == null) return 'Invalid number';
                              return null;
                            }
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                            controller: _durationCtrl,
                            keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Estimated Duration (hours) *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              if (double.tryParse(v) == null) return 'Invalid number';
                              return null;
                            }
                        ),
                        const SizedBox(height: 16),

                        const Text('Service Details',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descCtrl,
                          maxLength: 500,
                          minLines: 4,
                          maxLines: 6,
                          decoration: const InputDecoration(
                            labelText: 'Description of Your Services *',
                            helperText: 'Provide at least 50 characters',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().length < 50)
                              ? 'Please provide at least 50 characters'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _materialsCtrl,
                          minLines: 3,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Materials and Equipment (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text('Availability',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: loading ? null : () async {
                                  final now = DateTime.now();
                                  final picked = await showDatePicker(
                                    context: context,
                                    firstDate: now,
                                    lastDate:
                                    now.add(const Duration(days: 365)),
                                    initialDate: _selectedDate ?? now,
                                  );
                                  if (picked != null) {
                                    setState(() => _selectedDate = picked);
                                  }
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Available Date *',
                                    border: OutlineInputBorder(),
                                  ),
                                  child: Text(_selectedDate == null
                                      ? 'Select Date'
                                      : _fmtDate(_selectedDate)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: loading ? null : () async {
                                  final picked = await showTimePicker(
                                    context: context,
                                    initialTime: _selectedTime ??
                                        const TimeOfDay(hour: 9, minute: 0),
                                  );
                                  if (picked != null) {
                                    setState(() => _selectedTime = picked);
                                  }
                                },
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Available Time *',
                                    border: OutlineInputBorder(),
                                  ),
                                  child: Text(_selectedTime == null
                                      ? 'Select Time'
                                      : _selectedTime!.format(context)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: _agree,
                              onChanged: loading
                                  ? null
                                  : (v) => setState(() => _agree = v ?? false),
                            ),
                            const Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 12.0),
                                child: Text(
                                  'I confirm that I can perform this service as described, and I agree to the Terms and Conditions. *',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: loading
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: loading
                                    ? null
                                    : () {
                                  if (!_formKey.currentState!
                                      .validate()) return;
                                  if (_selectedDate == null ||
                                      _selectedTime == null) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                        content: Text(
                                            'Please select date & time')));
                                    return;
                                  }
                                  if (!_agree) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                        content: Text(
                                            'Please agree to the terms')));
                                    return;
                                  }

                                  context
                                      .read<CreateOfferCubit>()
                                      .submit(
                                    requestId: request.id,
                                    providerId: widget.providerId,
                                    price: _priceCtrl.text.trim(),
                                    availableDate:
                                    _fmtDate(_selectedDate),
                                    availableTime:
                                    _fmtTime(_selectedTime),
                                    estimatedDuration: _durationCtrl
                                        .text
                                        .trim(),
                                    materials: _materialsCtrl.text
                                        .trim()
                                        .isEmpty
                                        ? null
                                        : _materialsCtrl.text
                                        .trim(),
                                    description:
                                    _descCtrl.text.trim(),
                                  );
                                },
                                child: loading
                                    ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                                )
                                    : const Text('Submit Offer'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}