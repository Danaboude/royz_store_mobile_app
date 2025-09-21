import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../services/auth_service.dart';


// Auth States
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final String token;
  final Map<String, dynamic> user;

  const AuthAuthenticated({required this.token, required this.user});

  @override
  List<Object?> get props => [token, user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Auth Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignupRequested extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;
  final String businessName;
  final String businessType;

  const SignupRequested({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.businessName,
    required this.businessType,
  });

  @override
  List<Object?> get props => [email, password, firstName, lastName, phone, businessName, businessType];
}

class LogoutRequested extends AuthEvent {}

// Auth Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc({required AuthService authService}) 
      : _authService = authService,
        super(AuthInitial()) {
    
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      
      final isAuthenticated = await _authService.isAuthenticated();
      if (isAuthenticated) {
        final token = await _authService.getToken();
        final user = await _authService.getUserData();
        
        if (token != null && user != null) {
          emit(AuthAuthenticated(token: token, user: user));
        } else {
          emit(AuthUnauthenticated());
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      
      final response = await _authService.login(event.email, event.password);
      
      // Check if login was successful (backend returns token directly)
      if (response['token'] != null) {
        final token = await _authService.getToken();
        final user = await _authService.getUserData();
        
        if (token != null && user != null) {
          emit(AuthAuthenticated(token: token, user: user));
        } else {
          emit(AuthError('Login successful but no token received'));
        }
      } else {
        emit(AuthError(response['message'] ?? 'Login failed'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignupRequested(SignupRequested event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      
      final response = await _authService.signupAndLogin(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
        phone: event.phone,
        businessName: event.businessName,
        businessType: event.businessType,
      );
      
      // Check if signup and login was successful (backend returns token directly)
      if (response['token'] != null) {
        final token = await _authService.getToken();
        final user = await _authService.getUserData();
        
        if (token != null && user != null) {
          emit(AuthAuthenticated(token: token, user: user));
        } else {
          emit(AuthError('Signup successful but no token received'));
        }
      } else {
        emit(AuthError(response['message'] ?? 'Signup failed'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    try {
      emit(AuthLoading());
      await _authService.logout();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
} 