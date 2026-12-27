import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mnyet/domain/bloc/auth_event.dart';
import 'package:mnyet/domain/bloc/auth_state.dart';
import 'package:mnyet/repository/token_storage.dart';
import 'package:mnyet/repository/user.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({UserRepository? repository})
    : _repository = repository ?? userRepository,
      super(AuthState(user: (repository ?? userRepository).currentUser)) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthFetchProfileRequested>(_onFetchProfileRequested);
    on<AuthUpdateProfileRequested>(_onUpdateProfileRequested);
    on<AuthUpdatePasswordRequested>(_onUpdatePasswordRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final UserRepository _repository;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        user: _repository.currentUser,
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.check,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      final hasToken = await TokenStorage.hasToken();
      if (!hasToken) {
        emit(
          state.copyWith(
            user: _repository.currentUser,
            status: AuthActionStatus.success,
            lastAction: AuthActionType.check,
          ),
        );
        return;
      }
      final user = await _repository.fetchMe();
      emit(
        state.copyWith(
          user: user,
          status: AuthActionStatus.success,
          lastAction: AuthActionType.check,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          user: _repository.currentUser,
          status: AuthActionStatus.success,
          lastAction: AuthActionType.check,
        ),
      );
    }
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.signup,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      var user = await _repository.signUp(
        fullName: event.fullName,
        phoneNumber: event.phoneNumber,
        role: event.role,
        password: event.password,
      );

      // Auto-login to obtain tokens for the newly created user
      try {
        final auth = await _repository.login(
          phone: event.phoneNumber,
          password: event.password,
        );
        user = auth.user;
      } catch (_) {
        // User can still sign in manually if auto-login fails
      }

      emit(
        state.copyWith(
          user: user,
          status: AuthActionStatus.success,
          lastAction: AuthActionType.signup,
          message: 'Account created for ${user.fullName}!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthActionStatus.failure,
          lastAction: AuthActionType.signup,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.login,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      final auth = await _repository.login(
        phone: event.phone,
        password: event.password,
      );
      emit(
        state.copyWith(
          user: auth.user,
          status: AuthActionStatus.success,
          lastAction: AuthActionType.login,
          message: 'Welcome back, ${auth.user.fullName}!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthActionStatus.failure,
          lastAction: AuthActionType.login,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onFetchProfileRequested(
    AuthFetchProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.fetchProfile,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      final user = await _repository.fetchMe();
      emit(
        state.copyWith(
          user: user,
          status: AuthActionStatus.success,
          lastAction: AuthActionType.fetchProfile,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthActionStatus.failure,
          lastAction: AuthActionType.fetchProfile,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onUpdateProfileRequested(
    AuthUpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.updateProfile,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      final updatedUser = await _repository.updateProfile(
        fullName: event.fullName,
        phoneNumber: event.phoneNumber,
        role: event.role,
      );
      emit(
        state.copyWith(
          user: updatedUser,
          status: AuthActionStatus.success,
          lastAction: AuthActionType.updateProfile,
          message: 'Profile updated successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthActionStatus.failure,
          lastAction: AuthActionType.updateProfile,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onUpdatePasswordRequested(
    AuthUpdatePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.updatePassword,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      final message = await _repository.updatePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(
        state.copyWith(
          status: AuthActionStatus.success,
          lastAction: AuthActionType.updatePassword,
          message: message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthActionStatus.failure,
          lastAction: AuthActionType.updatePassword,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthActionStatus.loading,
        lastAction: AuthActionType.logout,
        clearError: true,
        clearMessage: true,
      ),
    );
    await _repository.logout();
    emit(
      state.copyWith(
        clearUser: true,
        status: AuthActionStatus.success,
        lastAction: AuthActionType.logout,
      ),
    );
  }
}
