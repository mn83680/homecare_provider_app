import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/cities_and_regions.dart';
import '../../cubit/register_cubit.dart';
import '../../cubit/register_state.dart';


class ServiceProviderStep3 extends StatefulWidget {
  const ServiceProviderStep3({super.key});

  @override
  State<ServiceProviderStep3> createState() => _ServiceProviderStep3State();
}

class _ServiceProviderStep3State extends State<ServiceProviderStep3> {
  final _formKey = GlobalKey<FormState>();
  final _yearsInBusinessOptions = ['1', '2', '3', '4', '5+'];
  final _employeeCountOptions = ['1-3', '4-10', '11-20', '20+'];
  final _serviceCategoriesOptions = ['Plumbing', 'Electrical', 'Cleaning', 'Painting', 'Gardening', 'Carpentry', 'HVAC', 'Roofing', 'Flooring'];

  // المتغيرات المحلية للحالة
  List<String> _selectedCategories = [];
  String? _selectedYears;
  String? _selectedEmployees;
  List<String> _selectedRegions = [];

  // ✅ تمت إضافة initState لمزامنة الحالة
  @override
  void initState() {
    super.initState();
    final currentState = context.read<RegisterCubit>().state;
    _selectedCategories = List<String>.from(currentState.serviceCategories);
    _selectedRegions = List<String>.from(currentState.serviceRegions);
    _selectedYears = currentState.yearsInBusiness.isEmpty ? null : currentState.yearsInBusiness;
    _selectedEmployees = currentState.employeeCount.isEmpty ? null : currentState.employeeCount;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Service Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Let's specify what services you offer", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          const Text('Service Categories', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          // Service Categories Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _serviceCategoriesOptions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 3.5, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemBuilder: (context, index) {
              final category = _serviceCategoriesOptions[index];
              final isSelected = _selectedCategories.contains(category);
              return GestureDetector(
                onTap: () => setState(() => isSelected ? _selectedCategories.remove(category) : _selectedCategories.add(category)),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF6A5AE0) : Colors.white,
                    border: Border.all(color: isSelected ? const Color(0xFF6A5AE0) : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(child: Text(category, style: TextStyle(color: isSelected ? Colors.white : Colors.black))),
                ),
              );
            },
          ),
          // Other form fields...
          const SizedBox(height: 24),
          const Text('Years in Business', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedYears,
            hint: const Text('Select experience'),
            items: _yearsInBusinessOptions.map((y) => DropdownMenuItem(value: y, child: Text(y))).toList(),
            onChanged: (v) => setState(() => _selectedYears = v),
            validator: (v) => v == null ? 'Please select years in business' : null,
          ),
          const SizedBox(height: 16),
          const Text('Number of Employees', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedEmployees,
            hint: const Text('Select size'),
            items: _employeeCountOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _selectedEmployees = v),
            validator: (v) => v == null ? 'Please select number of employees' : null,
          ),
          const SizedBox(height: 16),
          const Text('Service Regions', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            hint: const Text('Select regions'),
            items: CityRegionData.citiesWithRegions.keys
                .expand((city) => CityRegionData.citiesWithRegions[city]!
                .map((region) => '$region ($city)'))
                .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() {
              if (v != null && !_selectedRegions.contains(v)) _selectedRegions.add(v);
            }),
            validator: (v) => _selectedRegions.isEmpty ? 'Select at least one region' : null,
          ),
          Wrap(children: _selectedRegions.map((r) => Chip(label: Text(r), onDeleted: () => setState(() => _selectedRegions.remove(r)))).toList()),
          const SizedBox(height: 24),
          Row(
            children: [
              OutlinedButton(onPressed: () => context.read<RegisterCubit>().previousStep(), child: const Text('Previous')),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate() && _selectedCategories.isNotEmpty && _selectedRegions.isNotEmpty) {
                      context.read<RegisterCubit>().setStep3Data(
                        serviceCategories: _selectedCategories, serviceRegions: _selectedRegions,
                        employeeCount: _selectedEmployees!, yearsInBusiness: _selectedYears!,
                      );
                      context.read<RegisterCubit>().nextStep();
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A5AE0), minimumSize: const Size(double.infinity, 50)),
                  child: const Text('Next Step', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}