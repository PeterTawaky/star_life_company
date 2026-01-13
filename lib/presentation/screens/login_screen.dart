import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection_container.dart';
import '../../domain/usecases/login_usecase.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../widgets/login_form.dart';
import 'success_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  String _extractUsername(String email) {
    if (email.contains('@')) {
      return email.split('@')[0];
    }
    return email;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(
        loginUseCase: serviceLocator.get<LoginUseCase>(),
      ),
      child: Scaffold(
        body: SafeArea(
          child: BlocConsumer<LoginCubit, LoginState>(
            listener: (context, state) {
              if (state is LoginSuccess) {
                final userName = _extractUsername(state.email);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => SuccessScreen(
                      user: state.user,
                      userName: userName,
                      email: state.email,
                    ),
                  ),
                );
              } else if (state is LoginFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxWidth = constraints.maxWidth > 600 
                          ? 400.0 
                          : constraints.maxWidth;
                      
                      return Container(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: LoginForm(state: state),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}