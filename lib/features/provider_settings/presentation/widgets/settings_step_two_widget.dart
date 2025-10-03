// lib/features/provider_settings/presentation/widgets/settings_step_two_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // ✅ استيراد Bloc
// يجب استيراد ملفات Cubit و Entity الصحيحة حسب هيكل مشروعك

import '../../../services_management/cubit/services_cubit.dart';
import '../../../services_management/cubit/services_state.dart' show ServicesState, ServicesError, ServicesLoaded, ServicesLoading;
import '../../../services_management/domain/entities/ServiceEntity.dart'; // نفترض هذا المسار


class SettingsStepTwoWidget extends StatefulWidget {
  final Map<String, dynamic> initialData;
  final Function(Map<String, dynamic> data) onNext;
  final VoidCallback onBack;

  const SettingsStepTwoWidget({
    super.key,
    required this.initialData,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<SettingsStepTwoWidget> createState() => _SettingsStepTwoWidgetState();
}

class _SettingsStepTwoWidgetState extends State<SettingsStepTwoWidget> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, dynamic> data;

  late TextEditingController _bioController;
  late TextEditingController _yearsInBusinessController;
  late TextEditingController _employeeCountController;

  // ✅ قائمة الخدمات الفعلية التي سيتم جلبها من السيرفر
  List<ServiceEntity> _availableServiceEntities = [];

  // ✅ قائمة المناطق (تم تعديلها حسب الصورة)
  final List<String> _availableRegions = const [
    'Damascus Governorate', 'Aleppo Governorate', 'Homs Governorate',
    'Latakia Governorate', 'Hama Governorate', 'Tartus Governorate',
    'Deir ez-Zor Governorate', 'Al-Hasakah Governorate', 'Raqqa Governorate',
    'Daraa Governorate', 'Idlib Governorate', 'Quneitra Governorate',
    'As-Suwayda Governorate',
  ];

  late Set<String> _selectedCategories;
  late Set<String> _selectedRegions;

  @override
  void initState() {
    super.initState();
    data = Map<String, dynamic>.from(widget.initialData);

    _bioController = TextEditingController(text: data['bio']);
    _yearsInBusinessController =
        TextEditingController(text: data['yearsInBusiness']?.toString() ?? '');
    _employeeCountController =
        TextEditingController(text: data['employeeCount']?.toString() ?? '');

    _selectedCategories =
    Set<String>.from(data['serviceCategories'] ?? []);
    _selectedRegions =
    Set<String>.from(data['serviceRegions'] ?? []);

    // ✅ استدعاء الخدمات عند بدء التشغيل
    // نتأكد أن الكيوبت متوفر في السياق (context)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ServicesCubit>().fetchServices();
    });
  }

  @override
  void dispose() {
    _bioController.dispose();
    _yearsInBusinessController.dispose();
    _employeeCountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategories.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('الرجاء اختيار فئة خدمة واحدة على الأقل.')),
        );
        return;
      }

      final dataToSave = {
        'bio': _bioController.text,
        'yearsInBusiness': int.tryParse(_yearsInBusinessController.text) ?? 0,
        'employeeCount': int.tryParse(_employeeCountController.text) ?? 1,
        'serviceCategories': _selectedCategories.toList(), // نحفظ أسماء الخدمات
        'serviceRegions': _selectedRegions.toList(),
      };

      widget.onNext(dataToSave);
    }
  }

  @override
  Widget build(BuildContext context) {
    // نستخدم BlocConsumer للاستماع لحالة الكيوبت وبناء الواجهة
    return BlocConsumer<ServicesCubit, ServicesState>(
      listener: (context, state) {
        if (state is ServicesError) {
          // عرض رسالة الخطأ للمستخدم
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطأ في تحميل الخدمات: ${state.message}')),
          );
        } else if (state is ServicesLoaded) {
          // تحديث قائمة الخدمات عند تحميلها بنجاح
          setState(() {
            _availableServiceEntities = state.services;
          });
        }
      },
      builder: (context, state) {
        // نستخدم شرط بسيط لعرض حالة التحميل
        final isLoading = state is ServicesLoading;

        return SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أدخل معلومات ملفك التقني ومهاراتك',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 30),

                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    _buildInputField(
                      controller: _yearsInBusinessController,
                      label: 'سنوات الخبرة',
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                      value!.isEmpty ? 'عدد السنوات مطلوب' : null,
                    ),
                    _buildInputField(
                      controller: _employeeCountController,
                      label: 'عدد الموظفين',
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                      value!.isEmpty ? 'عدد الموظفين مطلوب' : null,
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // ✅ قسم اختيار الفئات - مرتبط بالكيوبت
                _buildSectionTitle(' اختر فئات الخدمات التي تقدمها'),

                if (isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_availableServiceEntities.isEmpty)
                  const Text('لا تتوفر فئات خدمات حالياً.')
                else
                  _buildChips(
                    // نمرر أسماء الخدمات من الكيوبت
                    items: _availableServiceEntities.map((e) => e.name).toList(),
                    selectedItems: _selectedCategories,
                    onSelectionChanged: (selected) {
                      setState(() => _selectedCategories = selected);
                    },
                  ),

                const SizedBox(height: 40),

                // ✅ قسم اختيار المناطق - تم تعديل القائمة مسبقاً
                _buildSectionTitle(' اختر المناطق الجغرافية التي تغطيها'),
                _buildChips(
                  items: _availableRegions, // القائمة الجديدة من الصورة
                  selectedItems: _selectedRegions,
                  onSelectionChanged: (selected) {
                    setState(() => _selectedRegions = selected);
                  },
                ),

                const SizedBox(height: 50),

                // أزرار
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: widget.onBack,
                      child:
                      const Text('السابق', style: TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      // يجب تعطيل الزر أثناء التحميل لمنع الإرسال المبكر
                      onPressed: isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                          : const Text('حفظ الإعدادات',
                          style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widgets مساعدة (بدون تغيير)

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    // ... الكود كما هو ...
    return Container(
      constraints: const BoxConstraints(maxWidth: 350),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  Widget _buildTextareaField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
  }) {
    // ... الكود كما هو ...
    return TextFormField(
      controller: controller,
      maxLines: 5,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: validator,
    );
  }

  Widget _buildSectionTitle(String title) {
    // ... الكود كما هو ...
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937)),
      ),
    );
  }

  Widget _buildChips({
    required List<String> items,
    required Set<String> selectedItems,
    required Function(Set<String> selected) onSelectionChanged,
  }) {
    // ... الكود كما هو ...
    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: items.map((item) {
        final isSelected = selectedItems.contains(item);
        return ChoiceChip(
          label: Text(item),
          selected: isSelected,
          selectedColor: const Color(0xFF4F46E5).withOpacity(0.1),
          checkmarkColor: const Color(0xFF4F46E5),
          labelStyle: TextStyle(
            color: isSelected
                ? const Color(0xFF4F46E5)
                : const Color(0xFF6B7280),
            fontWeight:
            isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
          onSelected: (selected) {
            final newSelected = Set<String>.from(selectedItems);
            if (selected) {
              newSelected.add(item);
            } else {
              newSelected.remove(item);
            }
            onSelectionChanged(newSelected);
          },
        );
      }).toList(),
    );
  }
}