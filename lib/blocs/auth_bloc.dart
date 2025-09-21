import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/auth_service.dart';
import 'dart:convert';

abstract class AuthEvent {}

class AppStarted extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}

class RegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String address;
  final String phone;
  RegisterRequested(
    this.name,
    this.email,
    this.password,
    this.address,
    this.phone,
  );
}

class LogoutRequested extends AuthEvent {}

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final Map<String, dynamic> user;
  Authenticated(this.user);
}

class Unauthenticated extends AuthState {
  final String? error;
  Unauthenticated([this.error]);
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService = AuthService();

  AuthBloc() : super(AuthInitial()) {
    on<AppStarted>((event, emit) async {
      emit(AuthLoading());
      // Only check for saved token and user data, do not call backend
      final token = await _authService.getToken();
      if (token != null && token.isNotEmpty) {
        _authService.setTokenHeader(token);
        final userRaw = await _authService.getUserDataRaw();
        if (userRaw != null) {
          try {
            final userMap = json.decode(userRaw) as Map<String, dynamic>?;
            if (userMap != null) {
              emit(Authenticated(userMap));
              return;
            }
          } catch (_) {}
        }
        // If token exists but no user data, still consider logged in (minimal info)
        emit(Authenticated({'token': token}));
        return;
      }
      emit(Unauthenticated());
    });
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await _authService.login(event.email, event.password);
        // Always save user data on login
        await _authService.saveUserData(user['user']);
        emit(Authenticated(user['user']));
      } catch (e) {
        emit(Unauthenticated(e.toString()));
      }
    });
    on<RegisterRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final response = await _authService.register(
          event.name,
          event.email,
          event.password,
          event.address,
          event.phone,
        );
        if (response['message'] == "User registered successfully") {
          final user = await _authService.login(event.email, event.password);
          await _authService.saveUserData(user['user']);
          emit(Authenticated(user['user']));
        }
      } catch (e) {
        emit(Unauthenticated(e.toString()));
      }
    });
    on<LogoutRequested>((event, emit) async {
      emit(AuthLoading());
      await _authService.logout();
      emit(Unauthenticated());
    });
  }
}
