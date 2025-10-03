import 'package:flutter/material.dart';

class SettingsStepFourWidget extends StatefulWidget {
  final Function() onBack;
  final Function(Map<String, dynamic> data) onSaveSecurity;

  const SettingsStepFourWidget({
    super.key,
    required this.onBack,
    required this.onSaveSecurity,
  });

  @override
  State<SettingsStepFourWidget> createState() => _SettingsStepFourWidgetState();
}

class _SettingsStepFourWidgetState extends State<SettingsStepFourWidget> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _currentPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmNewPasswordController;

  @override
  void initState() {
    super.initState();
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmNewPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  void _submitPasswordChange() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_newPasswordController.text != _confirmNewPasswordController.text) {
        // عرض رسالة خطأ: كلمات المرور غير متطابقة
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('كلمة المرور الجديدة وتأكيدها غير متطابقين.'), backgroundColor: Colors.red),
        );
        return;
      }

      final dataToSave = {
        'currentPassword': _currentPasswordController.text,
        'newPassword': _newPasswordController.text,
      };

      // هنا سنستخدم دالة onSaveSecurity لتمرير بيانات تغيير كلمة المرور
      widget.onSaveSecurity(dataToSave);

      // مسح الحقول بعد الإرسال الناجح
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmNewPasswordController.clear();
    }
  }

  // وظيفة وهمية لعرض نافذة تأكيد الحذف
  void _confirmDeleteAccount() {
    // ⚠️ يجب استخدام نافذة حوار (Dialog) بدلاً من alert()
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد حذف الحساب'),
          content: const Text('هل أنت متأكد من أنك تريد حذف حسابك؟ لا يمكن التراجع عن هذا الإجراء.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.of(context).pop();
                // ⚠️ يجب استدعاء دالة حذف الحساب هنا
                // cubit.deleteAccount();
              },
              child: const Text('حذف', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---------------------------------------------
        // القسم الأول: Security Settings (تغيير كلمة المرور)
        // ---------------------------------------------
        const Text(
          'Security Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 20),

        Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInputField(
                controller: _currentPasswordController,
                label: 'Current Password',
                isPassword: true,
                validator: (value) => value!.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: _newPasswordController,
                label: 'New Password',
                isPassword: true,
                validator: (value) => value!.length < 6 ? 'يجب أن لا تقل عن 6 أحرف' : null,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: _confirmNewPasswordController,
                label: 'Confirm New Password',
                isPassword: true,
                validator: (value) => value!.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 40),

              // زر Change Password
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitPasswordChange,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Change Password', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 60),

        // ---------------------------------------------
        // القسم الثاني: Delete Account (حذف الحساب)
        // ---------------------------------------------
        _buildDeleteAccountSection(),

        const SizedBox(height: 20),

        // زر العودة للخلف
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: widget.onBack,
            child: const Text('العودة للخطوة السابقة', style: TextStyle(color: Color(0xFF6B7280))),
          ),
        )
      ],
    );
  }

  // دالة مساعدة لبناء حقول الإدخال
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    bool isPassword = false,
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
          obscureText: isPassword,
          keyboardType: isPassword ? TextInputType.visiblePassword : TextInputType.text,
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
          validator: validator,
        ),
      ],
    );
  }

  // دالة مساعدة لبناء قسم حذف الحساب (مطابق للصورة)
  Widget _buildDeleteAccountSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2), // لون خلفية أحمر فاتح جداً
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Delete Account',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB91C1C), // نص أحمر داكن
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This action cannot be undone. All of your data will be permanently removed.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF991B1B), // نص أحمر أغمق قليلاً
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _confirmDeleteAccount,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626), // لون الزر الأحمر
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete Account', style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
