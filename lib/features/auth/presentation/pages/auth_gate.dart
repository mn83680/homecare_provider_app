// lib/features/auth/presentation/pages/auth_gate.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../login/presentaion/screen/login_screen.dart';
import '../../../providerdashbord/presentation/provider_dashboard_screen.dart';
import '../../cubit/auth_cubit.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is AuthAuthenticated) {
          return  ProviderDashboardScreen();
        }

        // AuthUnauthenticated أو أي حالة أخرى
        return const LoginPage();
      },
    );
  }
}