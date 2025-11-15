import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/register_cubit.dart';
import '../../cubit/register_state.dart';

class ServiceProviderStep4 extends StatefulWidget {
  const ServiceProviderStep4({super.key});

  @override
  State<ServiceProviderStep4> createState() => _ServiceProviderStep4State();
}

class _ServiceProviderStep4State extends State<ServiceProviderStep4> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _hourlyRateController = TextEditingController();
  final List<String> _selectedAvailability = [];
  bool _agreedToTerms = false;

  final List<String> _daysOfWeek = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  // ✅ تمت إضافة initState لمزامنة الحالة
  @override
  void initState() {
    super.initState();
    final currentState = context.read<RegisterCubit>().state;
    _bioController.text = currentState.bio;
    // لتجنب عرض "0.00" إذا كان الحقل فارغاً
    _hourlyRateController.text = currentState.hourlyRate == '0.00' ? '' : currentState.hourlyRate;
    _selectedAvailability.addAll(currentState.availability);
  }

  @override
  void dispose() {
    _bioController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  void _onDaySelected(String day, bool isSelected) {
    setState(() => isSelected ? _selectedAvailability.add(day) : _selectedAvailability.remove(day));
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      alignLabelWithHint: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ تم التغيير من BlocConsumer إلى BlocBuilder
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profile and Availability', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text("Tell us more about yourself and your working hours", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),

              TextFormField(
                controller: _bioController,
                maxLines: 4,
                decoration: _inputDecoration("Brief Biography / About Me"),
                validator: (v) => v!.isEmpty ? "Bio is required" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _hourlyRateController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("Hourly Rate (e.g., 50.00)"),
                validator: (v) => v!.isEmpty ? "Hourly rate is required" : null,
              ),
              const SizedBox(height: 24),

              const Text('Available Days', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: _daysOfWeek.map((day) {
                  final isSelected = _selectedAvailability.contains(day);
                  return FilterChip(
                    label: Text(day),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      _onDaySelected(day, selected);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Checkbox(
                    value: _agreedToTerms,
                    onChanged: (bool? newValue) {
                      setState(() {
                        _agreedToTerms = newValue ?? false;
                      });
                    },
                  ),
                  const Expanded(child: Text('I agree to the Terms and Conditions')),
                ],
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  OutlinedButton(onPressed: () => context.read<RegisterCubit>().previousStep(), child: const Text('Previous')),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: state.status == RegisterStatus.loading || !_agreedToTerms ? null : () {
                        if (_formKey.currentState!.validate() && _agreedToTerms) {
                          if (_selectedAvailability.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select your availability.')));
                            return;
                          }
                          context.read<RegisterCubit>().setStep4Data(
                            bio: _bioController.text,
                            availability: _selectedAvailability,
                            hourlyRate: _hourlyRateController.text,
                          );
                          context.read<RegisterCubit>().submitProviderRegistration();
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A5AE0), minimumSize: const Size(double.infinity, 50)),
                      child: state.status == RegisterStatus.loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Complete Registration', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}