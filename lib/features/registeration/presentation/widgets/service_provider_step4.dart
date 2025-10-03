import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// تم حذف: import 'package:file_picker/file_picker.dart';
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
  // تم حذف: final List<PlatformFile> _selectedImages = [];
  bool _agreedToTerms = false;

  final List<String> _daysOfWeek = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void dispose() {
    _bioController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  void _onDaySelected(String day, bool isSelected) {
    setState(() => isSelected ? _selectedAvailability.add(day) : _selectedAvailability.remove(day));
  }

  // تم حذف دالة _pickImages بالكامل.
  // Future<void> _pickImages() async {
  //   FilePickerResult? result = await FilePicker....
  // }


  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      alignLabelWithHint: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: (context, state) {
        if (state.status == RegisterStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error ?? 'Registration Failed'), backgroundColor: Colors.red),
          );
        }
      },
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

              // حقل Bio
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                decoration: _inputDecoration("Brief Biography / About Me"),
                validator: (v) => v!.isEmpty ? "Bio is required" : null,
              ),
              const SizedBox(height: 16),

              // حقل Hourly Rate
              TextFormField(
                controller: _hourlyRateController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration("Hourly Rate (e.g., 50.00)"),
                validator: (v) => v!.isEmpty ? "Hourly rate is required" : null,
              ),
              const SizedBox(height: 24),

              // حقل Availability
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


              // حقل الشروط والأحكام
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

              // أزرار التنقل والإكمال
              Row(
                children: [
                  OutlinedButton(onPressed: () => context.read<RegisterCubit>().previousStep(), child: const Text('Previous')),
                  const SizedBox(width: 16),
                  Expanded(
                    child: BlocBuilder<RegisterCubit, RegisterState>(
                      builder: (context, state) {
                        return ElevatedButton(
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
                        );
                      },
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