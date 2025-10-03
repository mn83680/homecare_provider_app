// lib/features/provider_settings/presentation/provider_settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:homeprovider/features/provider_settings/presentation/widgets/SettingsStepFourWidget.dart';
import 'package:homeprovider/features/provider_settings/presentation/widgets/settings_step_one_widget.dart';
import 'package:homeprovider/features/provider_settings/presentation/widgets/settings_step_three_widget.dart';
import 'package:homeprovider/features/provider_settings/presentation/widgets/settings_step_two_widget.dart';
// Widgets
// Provider Settings Cubit & State
import '../../services_management/domain/usecases/get_services.dart';
import '../cubit/provider_settings_cubit.dart';
import '../cubit/provider_settings_state.dart';
// Services Cubit
import '../../services_management/cubit/services_cubit.dart';
// UI
import '../../../home/widgets/nav_bar_widget.dart';
import '../domain/repositories/provider_settings_repository.dart';

const double tabletBreakpoint = 700.0;

class ProviderSettingsPage extends StatelessWidget {
  const ProviderSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isTabletView = MediaQuery.of(context).size.width >= tabletBreakpoint;

    // ✅ استخدام MultiBlocProvider لتوفير كلا الـ Cubits في مكان واحد
    return MultiBlocProvider(
      providers: [
        // 1. توفير Cubit الخاص بإعدادات الحساب
        BlocProvider<ProviderSettingsCubit>(
          create: (context) => ProviderSettingsCubit(
            context.read<ProviderSettingsRepository>(),
          )..fetchInitialData(), // جلب بيانات الحساب
        ),
        // 2. توفير Cubit الخاص بالخدمات
        BlocProvider<ServicesCubit>(
          create: (context) => ServicesCubit(
            // قراءة الـ UseCase الذي تم توفيره في main.dart
            getServicesUseCase: context.read<GetServicesUseCase>(),
          )..fetchServices(), // جلب قائمة الخدمات فوراً
        ),
      ],
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                NavBar(isTablet: isTabletView),
                const TabBar(
                  labelColor: Color(0xFF4F46E5),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Color(0xFF4F46E5),
                  tabs: [
                    Tab(text: "Profile"),
                    Tab(text: "Services"),
                    Tab(text: "Availability"),
                    Tab(text: "Security"),
                  ],
                ),
                Expanded(
                  // ✅ تم تغيير BlocProvider إلى BlocConsumer للاستماع لحالات ProviderSettingsCubit
                  child: BlocConsumer<ProviderSettingsCubit, ProviderSettingsState>(
                    listener: (context, state) {
                      if (state is ProviderSettingsFailure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.message), backgroundColor: Colors.red),
                        );
                      } else if (state is ProviderSettingsUpdateSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.message), backgroundColor: Colors.green),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is ProviderSettingsInitial || state is ProviderSettingsLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state is ProviderSettingsFailure) {
                        return Center(child: Text('Error: ${state.message}'));
                      }
                      if (state is ProviderSettingsLoaded) {
                        final cubit = context.read<ProviderSettingsCubit>();
                        final initialDataStepOne = {
                          ...state.userAccount.toJson(),
                          'bio': state.technicalProfile.bio,
                        };

                        // TabBarView الآن تعمل داخل سياق يحتوي على كلا الـ Cubits
                        return TabBarView(
                          children: [
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: SettingsStepOneWidget(
                                initialData: initialDataStepOne,
                                onNext: (data) => cubit.updateAccountDetails(data),
                              ),
                            ),
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              // SettingsStepTwoWidget سيجد الآن ServicesCubit الجاهز مع بياناته
                              child: SettingsStepTwoWidget(
                                initialData: state.technicalProfile.toJson(),
                                onNext: (data) => cubit.updateServices(data),
                                onBack: () {},
                              ),
                            ),
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: SettingsStepThreeWidget(
                                initialData: state.technicalProfile.toJson(),
                                onNext: (data) => cubit.updateAvailability(data),
                                onBack: () {},
                              ),
                            ),
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: SettingsStepFourWidget(
                                onBack: () {},
                                onSaveSecurity: (data) {
                                  debugPrint("Security data: $data");
                                },
                              ),
                            ),
                          ],
                        );
                      }
                      return const Center(child: Text('An unexpected error occurred.'));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}