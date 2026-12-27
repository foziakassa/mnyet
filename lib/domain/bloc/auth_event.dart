import 'package:mnyet/repository/user.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

final class AuthSignUpRequested extends AuthEvent {
  const AuthSignUpRequested({
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    required this.password,
  });

  final String fullName;
  final String phoneNumber;
  final UserRole role;
  final String password;
}

final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.phone,
    required this.password,
  });

  final String phone;
  final String password;
}

final class AuthFetchProfileRequested extends AuthEvent {
  const AuthFetchProfileRequested();
}

final class AuthUpdateProfileRequested extends AuthEvent {
  const AuthUpdateProfileRequested({
    required this.fullName,
    required this.phoneNumber,
    required this.role,
  });

  final String fullName;
  final String phoneNumber;
  final UserRole role;
}

final class AuthUpdatePasswordRequested extends AuthEvent {
  const AuthUpdatePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
