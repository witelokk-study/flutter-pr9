import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc({required AuthService authService})
      : _authService = authService,
        super(const AuthInitial()) {
    on<CheckAccount>(_onCheckAccount);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<ToggleAuthMode>(_onToggleAuthMode);
  }

  Future<void> _onCheckAccount(CheckAccount event, Emitter<AuthState> emit) async {
    emit(const AuthChecking());
    try {
      final hasAccount = await _authService.hasAccount();
      if (hasAccount) {
        emit(const AuthLogin());
      } else {
        emit(const AuthRegister());
      }
    } catch (_) {
      emit(const AuthRegister());
    }
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading(true));
    final success = await _authService.login(event.username, event.password);
    if (success) {
      emit(const AuthAuthenticated());
    } else {
      emit(const AuthFailure('Неверные учетные данные', true));
      emit(const AuthLogin());
    }
  }

  Future<void> _onRegisterRequested(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading(false));
    final success = await _authService.register(event.username, event.password);
    if (success) {
      emit(const AuthAuthenticated());
    } else {
      emit(const AuthFailure('Не удалось зарегистрироваться', false));
      emit(const AuthRegister());
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    await _authService.logout();
    emit(const AuthLogin());
  }

  void _onToggleAuthMode(ToggleAuthMode event, Emitter<AuthState> emit) {
    if (state is AuthRegister || (state is AuthFailure && !(state as AuthFailure).isLogin)) {
      emit(const AuthLogin());
    } else {
      emit(const AuthRegister());
    }
  }
}
