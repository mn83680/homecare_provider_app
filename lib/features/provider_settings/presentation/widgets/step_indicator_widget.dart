import 'package:flutter/material.dart';
import 'package:homeprovider/features/provider_settings/presentation/widgets/settings_step_three_widget.dart';
import 'SettingsStepFourWidget.dart';
import 'settings_step_two_widget.dart'; // services

class SettingsTabsPage extends StatelessWidget {
  const SettingsTabsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // عدد التبويبات
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Settings"),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Color(0xFF4F46E5),
            unselectedLabelColor: Colors.black26,
            indicatorColor: Color(0xFF4F46E5),
            tabs: [
              Tab(text: "Profile"),
              Tab(text: "Services"),
              Tab(text: "Availability"),
              Tab(text: "Security"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Profile Tab
            Center(child: Text("Profile settings here")),

            // Services Tab (بدل SettingsStepTwoWidget)
            SettingsStepTwoWidget(
              initialData: const {},
              onNext: (data) {
                // هنا احفظ البيانات أو مررها إلى Cubit/Bloc
                debugPrint("Services data: $data");
              },
              onBack: () {},
            ),
            SettingsStepThreeWidget(
              initialData: const {},
              onNext: (data) {
                // هنا احفظ البيانات أو مررها إلى Cubit/Bloc
                debugPrint("Availability data: $data");
              },
              onBack: () {},
            ),


            // Security Tab (كلمة مرور + حذف الحساب)
            SettingsStepFourWidget(
              onBack: () {}, // مش مهم هون
              onSaveSecurity: (data) {
                debugPrint("Security data: $data");
              },
            ),
          ],
        ),
      ),
    );
  }
}
