import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/local_storage_service.dart';
import '../../../../core/utils/cities_and_regions.dart';
import '../domain/entities/service_provider_registration_params.dart';
import '../domain/usecases/register_service_provider.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final RegisterServiceProviderUseCase _registerUseCase;
  final LocalStorageService _localStorageService;

  RegisterCubit(this._registerUseCase, this._localStorageService)
      : super(const RegisterState(userType: UserType.serviceProvider));

  void setUserType(UserType userType) {
    emit(state.copyWith(userType: userType));
  }

  void nextStep() {
    if (state.serviceProviderStep < 4) {
      emit(state.copyWith(serviceProviderStep: state.serviceProviderStep + 1));
    }
  }

  void previousStep() {
    if (state.serviceProviderStep > 1) {
      emit(state.copyWith(serviceProviderStep: state.serviceProviderStep - 1));
    }
  }

  void setStep1Data({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String companyName,
  }) {
    emit(state.copyWith(
      email: email, password: password, firstName: firstName,
      lastName: lastName, phone: phone, companyName: companyName,
    ));
  }

  void setStep2Data({ required String city, required String region }) {
    emit(state.copyWith(city: city, region: region));
  }

  void setStep3Data({
    required List<String> serviceCategories,
    required List<String> serviceRegions,
    required String employeeCount,
    required String yearsInBusiness,
  }) {
    emit(state.copyWith(
      serviceCategories: serviceCategories, serviceRegions: serviceRegions,
      employeeCount: employeeCount, yearsInBusiness: yearsInBusiness,
    ));
  }

  void setStep4Data({
    required String bio,
    required List<String> availability,
    required String hourlyRate,
  }) {
    emit(state.copyWith(
      bio: bio, availability: availability, hourlyRate: hourlyRate,
    ));
  }

  // ✅ تم إعادة إضافة هذه الدوال
  void onCityChanged(String? city) {
    if (city == null || city.isEmpty) {
      emit(state.copyWith(city: '', region: '', availableRegions: []));
      return;
    }
    final regions = CityRegionData.citiesWithRegions[city] ?? [];
    emit(state.copyWith(city: city, region: '', availableRegions: regions));
  }

  void onRegionChanged(String? region) {
    if (region == null || region.isEmpty) return;
    emit(state.copyWith(region: region));
  }

  Future<void> submitProviderRegistration() async {
    emit(state.copyWith(status: RegisterStatus.loading));

    final params = ServiceProviderRegistrationParams(
      email: state.email,
      password: state.password,
      firstName: state.firstName,
      lastName: state.lastName,
      phone: state.phone,
      city: state.city,
      region: state.region,
      serviceCategories: state.serviceCategories,
      serviceRegions: state.serviceRegions,
      employeeCount: state.employeeCount,
      bio: state.bio,
      availability: state.availability,
      yearsInBusiness: state.yearsInBusiness,
      payment: state.hourlyRate.isEmpty ? '0.00' : state.hourlyRate,
      active: state.active,
    );

    final result = await _registerUseCase(params);

    result.fold(
          (failure) {
        emit(state.copyWith(status: RegisterStatus.failure, error: failure.message));
      },
          (response) async {
        await _localStorageService.saveToken(response.accessToken, response.refreshToken);
        await _localStorageService.saveUserId(response.userId.toString());
        emit(state.copyWith(status: RegisterStatus.success, data: {
          'access': response.accessToken,
          'refresh': response.refreshToken,
          'user_id': response.userId
        }));
      },
    );
  }
}