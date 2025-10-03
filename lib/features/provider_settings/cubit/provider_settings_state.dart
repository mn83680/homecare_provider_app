import 'package:equatable/equatable.dart';

import '../domain/entities/technical_profile.dart';
import '../domain/entities/user_account.dart';


abstract class ProviderSettingsState extends Equatable {
  const ProviderSettingsState();

  @override
  List<Object?> get props => [];
}

class ProviderSettingsInitial extends ProviderSettingsState {}

class ProviderSettingsLoading extends ProviderSettingsState {}

class ProviderSettingsLoaded extends ProviderSettingsState {
  final UserAccount userAccount;
  final TechnicalProfile technicalProfile;

  const ProviderSettingsLoaded({
    required this.userAccount,
    required this.technicalProfile,
  });

  @override
  List<Object?> get props => [userAccount, technicalProfile];
}

// A generic state for update operations
class ProviderSettingsUpdateInProgress extends ProviderSettingsLoaded {
  const ProviderSettingsUpdateInProgress({
    required super.userAccount,
    required super.technicalProfile,
  });
}

class ProviderSettingsUpdateSuccess extends ProviderSettingsLoaded {
  final String message;

  const ProviderSettingsUpdateSuccess({
    required this.message,
    required super.userAccount,
    required super.technicalProfile,
  });

  @override
  List<Object?> get props => [message, userAccount, technicalProfile];
}

class ProviderSettingsFailure extends ProviderSettingsState {
  final String message;

  const ProviderSettingsFailure({required this.message});

  @override
  List<Object?> get props => [message];
}