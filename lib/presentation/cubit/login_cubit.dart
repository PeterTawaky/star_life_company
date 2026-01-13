import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase loginUseCase;

  LoginCubit({required this.loginUseCase}) : super(LoginInitial());

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 6;
  }

  void validateAndLogin(String email, String password) async {
    String? emailError;
    String? passwordError;

    if (email.isEmpty) {
      emailError = 'Email is required';
    } else if (!_isValidEmail(email)) {
      emailError = 'Please enter a valid email';
    }

    if (password.isEmpty) {
      passwordError = 'Password is required';
    } else if (!_isValidPassword(password)) {
      passwordError = 'Password must be at least 6 characters';
    }

    if (emailError != null || passwordError != null) {
      emit(LoginValidationError(
        emailError: emailError,
        passwordError: passwordError,
      ));
      return;
    }

    emit(LoginLoading());

    try {
      final user = await loginUseCase('emilys', 'emilyspass');
      emit(LoginSuccess(user: user, email: email));
    } catch (e) {
      emit(LoginFailure(message: e.toString().replaceAll('Exception: ', '')));
    }
  }

  void resetState() {
    emit(LoginInitial());
  }
}