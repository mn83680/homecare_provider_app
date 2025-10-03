import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:homeprovider/core/auth_client.dart';
import 'package:homeprovider/core/local_storage_service.dart';
import 'core/ApiClient.dart';

// Auth
import 'package:homeprovider/features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/auth_gate.dart';

// Login Layer
import 'package:homeprovider/features/login/domain/repossitory/auth_repository.dart';
import 'package:homeprovider/features/login/data/DataSource/auth_remote_data_source.dart';
import 'package:homeprovider/features/login/data/repository_imp/auth_repository_impl.dart';
import 'package:homeprovider/features/login/domain/usecases/login_usecase.dart';
import 'package:homeprovider/features/login/cubit/login_cubit.dart';

// Registeration Layer
import 'features/registeration/data/datasources/register_remote_data_source.dart';
import 'features/registeration/data/repositories/register_repository_impl.dart';
import 'features/registeration/domain/repositories/register_repository.dart';
import 'features/registeration/domain/usecases/register_service_provider.dart';

// Provider Settings Layer
import 'package:homeprovider/features/provider_settings/data/datasources/provider_settings_remote_data_source.dart';
import 'package:homeprovider/features/provider_settings/data/repositories/provider_settings_repository_impl.dart';
import 'package:homeprovider/features/provider_settings/domain/repositories/provider_settings_repository.dart';

// Services Layer
import 'package:homeprovider/features/services_management/data/datasources/services_remote_data_source.dart';
import 'package:homeprovider/features/services_management/data/repositories/services_repository_impl.dart';
import 'package:homeprovider/features/services_management/domain/repositories/services_repository.dart';
import 'package:homeprovider/features/services_management/domain/usecases/get_services.dart';
import 'features/services_management/cubit/services_cubit.dart';

// My Offers Layer
import 'package:homeprovider/features/my_offers/data/datasources/my_offers_remote_data_source.dart';
import 'package:homeprovider/features/my_offers/data/repositories/my_offers_repository_impl.dart';
import 'package:homeprovider/features/my_offers/domain/repositories/my_offers_repository.dart';
import 'package:homeprovider/features/my_offers/domain/usecases/get_my_offers.dart';

// Available Requests Layer
import 'package:homeprovider/features/available_requests/data/datasources/available_requests_remote_data_source.dart';
import 'package:homeprovider/features/available_requests/data/repositories/available_requests_repository_impl.dart';
import 'package:homeprovider/features/available_requests/domain/repositories/available_requests_repository.dart';
import 'package:homeprovider/features/available_requests/domain/usecases/get_available_requests.dart';
import 'features/available_requests/cubit/available_requests_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Core Services
  final localStorageService = LocalStorageService();
  final authDio = AuthClient.create();
  final apiDio = ApiClient.create();

  // 2. Login Layer
  final authRemoteDataSource = AuthRemoteDataSource(authDio);
  final authRepository = AuthRepositoryImpl(authRemoteDataSource, storage: localStorageService);
  final loginUseCase = LoginUseCase(authRepository);

  // 3. Registeration Layer
  final registerRemoteDataSource = RegisterRemoteDataSourceImpl(dio: authDio);
  final registerRepository = RegisterRepositoryImpl(remoteDataSource: registerRemoteDataSource);
  final registerServiceProviderUseCase = RegisterServiceProviderUseCase(registerRepository);

  // 4. Provider Settings Layer
  final providerSettingsRemoteDataSource = ProviderSettingsRemoteDataSourceImpl(dio: authDio);
  final providerSettingsRepository = ProviderSettingsRepositoryImpl(providerSettingsRemoteDataSource);

  // 5. Services Layer
  final servicesRemoteDataSource = ServicesRemoteDataSource(apiDio);
  final servicesRepository = ServicesRepositoryImpl(servicesRemoteDataSource);
  final getServicesUseCase = GetServicesUseCase(servicesRepository);

  // 6. My Offers Layer
  final myOffersRemoteDataSource = MyOffersRemoteDataSourceImpl(dio: apiDio);
  final myOffersRepository = MyOffersRepositoryImpl(remoteDataSource: myOffersRemoteDataSource);
  final getMyOffersUseCase = GetMyOffersUseCase(myOffersRepository);

  // 7. Available Requests Layer
  final availableRequestsRemoteDataSource = AvailableRequestsRemoteDataSourceImpl(dio: apiDio);
  final availableRequestsRepository = AvailableRequestsRepositoryImpl(
    remoteDataSource: availableRequestsRemoteDataSource,
    localStorageService: localStorageService,
  );
  final getAvailableRequestsUseCase = GetAvailableRequestsUseCase(availableRequestsRepository);

  runApp(
    MultiRepositoryProvider(
      providers: [
        // Core
        RepositoryProvider<LocalStorageService>.value(value: localStorageService),
        // Auth & Login
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<LoginUseCase>.value(value: loginUseCase),
        // Registeration
        RepositoryProvider<RegisterRepository>.value(value: registerRepository),
        RepositoryProvider<RegisterServiceProviderUseCase>.value(value: registerServiceProviderUseCase),
        // Provider Settings
        RepositoryProvider<ProviderSettingsRepository>.value(value: providerSettingsRepository),
        // Services
        RepositoryProvider<ServicesRepository>.value(value: servicesRepository),
        RepositoryProvider<GetServicesUseCase>.value(value: getServicesUseCase),
        // My Offers
        RepositoryProvider<GetMyOffersUseCase>.value(value: getMyOffersUseCase),
        // Available Requests
        RepositoryProvider<AvailableRequestsRepository>.value(value: availableRequestsRepository),
        RepositoryProvider<GetAvailableRequestsUseCase>.value(value: getAvailableRequestsUseCase),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(
            context.read<AuthRepository>(),
            context.read<LocalStorageService>(),
          )..checkAuthentication(),
        ),
        BlocProvider<LoginCubit>(
          create: (context) => LoginCubit(context.read<LoginUseCase>()),
        ),
        BlocProvider<ServicesCubit>(
          create: (context) => ServicesCubit(
            getServicesUseCase: context.read<GetServicesUseCase>(),
          ),
        ),
        BlocProvider<AvailableRequestsCubit>(
          create: (context) => AvailableRequestsCubit(
            getAvailableRequestsUseCase: context.read<GetAvailableRequestsUseCase>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'HomeCarePro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6A5AE0)),
        ),
        home: const AuthGate(),
      ),
    );
  }
}