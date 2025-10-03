// lib/features/provider_settings/presentation/widgets/settings_step_one_widget.dart

import 'package:flutter/material.dart';

class SettingsStepOneWidget extends StatefulWidget {
  final Map<String, dynamic> initialData;
  final Function(Map<String, dynamic> data) onNext;

  const SettingsStepOneWidget({
    super.key,
    required this.initialData,
    required this.onNext,
  });

  @override
  State<SettingsStepOneWidget> createState() => _SettingsStepOneWidgetState();
}

class _SettingsStepOneWidgetState extends State<SettingsStepOneWidget> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, dynamic> data;

  // تعريف جميع المتحكمات
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _cityController;
  late TextEditingController _regionController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    data = Map<String, dynamic>.from(widget.initialData);

    // ✅ تهيئة جميع المتحكمات مع قيمة افتراضية (?? '') لحل LateInitializationError
    _firstNameController = TextEditingController(text: data['firstName'] ?? '');
    _lastNameController = TextEditingController(text: data['lastName'] ?? '');
    _emailController = TextEditingController(text: data['email'] ?? '');
    _phoneController = TextEditingController(text: data['phone'] ?? '');
    _cityController = TextEditingController(text: data['city'] ?? 'Select City');
    _regionController = TextEditingController(text: data['region'] ?? '');
    _bioController = TextEditingController(text: data['bio'] ?? '');
  }

  @override
  void dispose() {
    // حذف جميع المتحكمات
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final dataToSave = {
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'city': _cityController.text,
        'region': _regionController.text,
        'bio': _bioController.text,
      };

      widget.onNext(dataToSave);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          const Text(
            'Basic Information',
            style: TextStyle(
              fontSize: 18, // تم تعديل حجم الخط ليتناسب مع القسم
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 30),

          // عرض الحقول بشكل عمودي
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الاسم الأول
              _buildInputField(
                controller: _firstNameController,
                label: 'First Name',
                validator: (value) => value!.isEmpty ? 'First Name is required' : null,
              ),
              // الاسم الأخير
              _buildInputField(
                controller: _lastNameController,
                label: 'Last Name',
                validator: (value) => value!.isEmpty ? 'Last Name is required' : null,
              ),
              // البريد الإلكتروني
              _buildInputField(
                controller: _emailController,
                label: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value!.isEmpty || !value.contains('@') ? 'Invalid email address' : null,
              ),
              // رقم الهاتف
              _buildInputField(
                controller: _phoneController,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                validator: (value) => value!.length < 9 ? 'Phone number is invalid' : null,
              ),
              // المدينة
              _buildInputField(
                controller: _cityController,
                label: 'City',
                validator: (value) => value!.isEmpty ? 'City is required' : null,
              ),
              // المنطقة
              _buildInputField(
                controller: _regionController,
                label: 'Region',
                validator: (value) => value!.isEmpty ? 'Region is required' : null,
              ),
              // Bio / About
              _buildBioField(
                controller: _bioController,
                label: 'Bio / About',
              ),
            ].expand((element) => [element, const SizedBox(height: 20)]).toList(),
          ),

          const SizedBox(height: 30),

          // زر "Update Profile"
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Update Profile', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ إضافة الـ Label فوق حقل الإدخال ليتطابق مع الصورة
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            // ✅ تم ترك labelText فارغاً هنا لأننا أضفنا Label كـ Widget منفصل
            //    لكن تم إبقاء الإعدادات الداخلية لتتناسب مع التصميم
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            filled: true,
            fillColor: Colors.white, // تغيير إلى الأبيض ليطابق الصورة
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildBioField({
    required TextEditingController controller,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 5,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}