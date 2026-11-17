enum UserRole { marketer, buyer }

class AppUser {
  final String fullName;
  final String phoneNumber;
  final UserRole role;
  final String? password;

  const AppUser({
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    this.password,
  });
}

class UserRepository {
  final List<AppUser> users = [
    const AppUser(
      fullName: 'Sara Bekele',
      phoneNumber: '0911000001',
      role: UserRole.buyer,
    ),
    const AppUser(
      fullName: 'Abel Tesfaye',
      phoneNumber: '0911000002',
      role: UserRole.marketer,
    ),
  ];

  AppUser? currentUser;

  AppUser signUp({
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    String? password,
  }) {
    final user = AppUser(
      fullName: fullName.trim(),
      phoneNumber: phoneNumber.trim(),
      role: role,
      password: password,
    );
    users.add(user);
    currentUser = user;
    return user;
  }
}

final userRepository = UserRepository();
