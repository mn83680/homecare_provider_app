import 'package:bloc/bloc.dart';
import '../domain/repositories/provider_settings_repository.dart';
import 'provider_settings_state.dart';
import '../../../../core/local_storage_service.dart'; // To get user ID

class ProviderSettingsCubit extends Cubit<ProviderSettingsState> {
  final ProviderSettingsRepository _repository;
  final LocalStorageService _localStorage = LocalStorageService();

  ProviderSettingsCubit(this._repository) : super(ProviderSettingsInitial());

  // Method to load all initial data
  Future<void> fetchInitialData() async {
    emit(ProviderSettingsLoading());
    final userId = await _localStorage.getUserId();
    if (userId == null) {
      emit(const ProviderSettingsFailure(message: "User not found. Please log in again."));
      return;
    }

    final accountDetailsResult = await _repository.getAccountDetails(userId.toString());
    final techProfileResult = await _repository.getTechnicalProfile(userId.toString());

    accountDetailsResult.fold(
            (failure) => emit(ProviderSettingsFailure(message: failure.message)),
            (account) {
          techProfileResult.fold(
                  (failure) => emit(ProviderSettingsFailure(message: failure.message)),
                  (techProfile) {
                emit(ProviderSettingsLoaded(userAccount: account, technicalProfile: techProfile));
              }
          );
        }
    );
  }

  // Method to update account details (Step 1)
  Future<void> updateAccountDetails(Map<String, dynamic> data) async {
    if (state is! ProviderSettingsLoaded) return;
    final currentState = state as ProviderSettingsLoaded;

    emit(ProviderSettingsUpdateInProgress(userAccount: currentState.userAccount, technicalProfile: currentState.technicalProfile));
    final userId = (await _localStorage.getUserId()).toString();

    // Update account
    final accountResult = await _repository.updateAccountDetails(userId, {
      'firstName': data['firstName'],
      'lastName': data['lastName'],
      'email': data['email'],
      'phone': data['phone'],
      'city': data['city'],
      'region': data['region'],
    });

    // Update technical profile (for bio)
    final techProfileResult = await _repository.updateTechnicalProfile(userId,
      currentState.technicalProfile.copyWith(bio: data['bio']).toJson(),
    );

    accountResult.fold(
          (failure) => emit(ProviderSettingsFailure(message: failure.message)),
          (updatedAccount) {
        techProfileResult.fold(
              (failure) => emit(ProviderSettingsFailure(message: failure.message)),
              (updatedTechProfile) {
            emit(ProviderSettingsUpdateSuccess(
              message: "Profile updated successfully!",
              userAccount: updatedAccount,
              technicalProfile: updatedTechProfile,
            ));
          },
        );
      },
    );
  }

  // Method to update services (Step 2)
  Future<void> updateServices(Map<String, dynamic> data) async {
    if (state is! ProviderSettingsLoaded) return;
    final currentState = state as ProviderSettingsLoaded;

    emit(ProviderSettingsUpdateInProgress(userAccount: currentState.userAccount, technicalProfile: currentState.technicalProfile));
    final userId = (await _localStorage.getUserId()).toString();

    final updatedProfile = currentState.technicalProfile.copyWith(
      bio: data['bio'],
      yearsInBusiness: data['yearsInBusiness'],
      employeeCount: data['employeeCount'],
      serviceCategories: List<String>.from(data['serviceCategories']),
      serviceRegions: List<String>.from(data['serviceRegions']),
    );

    final result = await _repository.updateTechnicalProfile(userId, updatedProfile.toJson());

    result.fold(
            (failure) => emit(ProviderSettingsFailure(message: failure.message)),
            (_) => emit(ProviderSettingsUpdateSuccess(
          message: "Services updated successfully!",
          userAccount: currentState.userAccount,
          technicalProfile: updatedProfile,
        ))
    );
  }

  // Method to update availability (Step 3)
  Future<void> updateAvailability(Map<String, dynamic> data) async {
    if (state is! ProviderSettingsLoaded) return;
    final currentState = state as ProviderSettingsLoaded;

    emit(ProviderSettingsUpdateInProgress(userAccount: currentState.userAccount, technicalProfile: currentState.technicalProfile));
    final userId = (await _localStorage.getUserId()).toString();

    final updatedProfile = currentState.technicalProfile.copyWith(
      availability: data['availability'],
    );

    final result = await _repository.updateTechnicalProfile(userId, updatedProfile.toJson());

    result.fold(
            (failure) => emit(ProviderSettingsFailure(message: failure.message)),
            (_) => emit(ProviderSettingsUpdateSuccess(
          message: "Availability updated successfully!",
          userAccount: currentState.userAccount,
          technicalProfile: updatedProfile,
        ))
    );
  }
}