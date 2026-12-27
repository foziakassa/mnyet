import 'package:mnyet/domain/model/user_model.dart';

enum AuthActionStatus { initial, loading, success, failure }

enum AuthActionType {
  check,
  signup,
  login,
  fetchProfile,
  updateProfile,
  updatePassword,
  logout,
}

class AuthState {
  const AuthState({
    this.user,
    this.status = AuthActionStatus.initial,
    this.lastAction,
    this.message,
    this.errorMessage,
  });

  final UserModel? user;
  final AuthActionStatus status;
  final AuthActionType? lastAction;
  final String? message;
  final String? errorMessage;

  bool get isSeller => user?.isSeller ?? false;

  bool isLoadingFor(AuthActionType action) =>
      status == AuthActionStatus.loading && lastAction == action;

  AuthState copyWith({
    UserModel? user,
    bool clearUser = false,
    AuthActionStatus? status,
    AuthActionType? lastAction,
    String? message,
    bool clearMessage = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      status: status ?? this.status,
      lastAction: lastAction ?? this.lastAction,
      message: clearMessage ? null : (message ?? this.message),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
