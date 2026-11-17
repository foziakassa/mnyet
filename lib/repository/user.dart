enum UserRole { marketer, buyer }

class AppUser {
  final String fullName;
  final String phoneNumber;
  final UserRole role;
  final String? email;
  final String? password;
  final bool isVerified;

  const AppUser({
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    this.email,
    this.password,
    this.isVerified = false,
  });
}

class UserRepository {
  final List<AppUser> users = [
    const AppUser(
      fullName: 'Abebe Bikila',
      phoneNumber: '+251 912 345 678',
      email: 'abebe@example.com',
      role: UserRole.buyer,
      isVerified: true,
    ),
    const AppUser(
      fullName: 'Sara Bekele',
      phoneNumber: '0911000001',
      email: 'sara@example.com',
      role: UserRole.buyer,
    ),
    const AppUser(
      fullName: 'Abel Tesfaye',
      phoneNumber: '0911000002',
      email: 'abel@example.com',
      role: UserRole.marketer,
    ),
  ];

  late AppUser? currentUser = users.first;

  AppUser signUp({
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    String? email,
    String? password,
  }) {
    final user = AppUser(
      fullName: fullName.trim(),
      phoneNumber: phoneNumber.trim(),
      role: role,
      email: email,
      password: password,
      isVerified: true,
    );
    users.add(user);
    currentUser = user;
    return user;
  }
}

final userRepository = UserRepository();
