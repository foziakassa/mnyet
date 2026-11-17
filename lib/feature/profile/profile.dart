import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/repository/user.dart';
import 'package:mnyet/routes/app_routes.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out from mnYet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.go(AppRoutes.signin);
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = userRepository.currentUser;
    final String fullName = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : 'Abebe Bikila';
    final String phone = user?.phoneNumber.isNotEmpty == true
        ? user!.phoneNumber
        : '+251 912 345 678';
    final String email = user?.email ?? 'abebe@example.com';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          children: [
            // -----------------------------------------------------------
            // Top Card: User Profile Information
            // -----------------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Circular Avatar with Teal Ring & Camera Badge
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF38B2AC),
                              width: 3,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 46,
                            backgroundColor: Color(0xFFE2E8F0),
                            backgroundImage: NetworkImage(
                              'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=300',
                            ),
                            child: Icon(
                              Icons.person,
                              size: 48,
                              color: Color(0xFF2C698D),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () {},
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E5B7A),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // User Full Name + Verified Checkmark
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified,
                        color: Color(0xFF0288D1),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Phone and Email
                  Text(
                    '$phone • $email',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Edit Profile Gradient Button
                  Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF5B9BAE),
                          Color(0xFF1A5674),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A5674).withValues(alpha: 0.22),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {},
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit_outlined,
                                color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Edit Profile',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // -----------------------------------------------------------
            // Bottom Card: Options & Navigation Menu
            // -----------------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 1. Saved Favorites
                  _ProfileMenuItem(
                    icon: Icons.favorite,
                    iconColor: const Color(0xFFE53935),
                    iconBgColor: const Color(0xFFFFEEF0),
                    title: 'Saved Favorites',
                    onTap: () => context.go(AppRoutes.favorites),
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

                  // 2. Language / ቋንቋ
                  _ProfileMenuItem(
                    icon: Icons.translate_rounded,
                    iconColor: const Color(0xFF5C6BC0),
                    iconBgColor: const Color(0xFFEFF2FE),
                    title: 'Language / ቋንቋ',
                    subtitle: 'English (US) & አማርኛ',
                    badgeText: 'English',
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

                  // 3. Help & FAQ
                  _ProfileMenuItem(
                    icon: Icons.help_outline_rounded,
                    iconColor: const Color(0xFF2E7D32),
                    iconBgColor: const Color(0xFFE8F5E9),
                    title: 'Help & FAQ',
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

                  // 4. Privacy & Terms
                  _ProfileMenuItem(
                    icon: Icons.lock_outline_rounded,
                    iconColor: const Color(0xFF1976D2),
                    iconBgColor: const Color(0xFFE3F2FD),
                    title: 'Privacy & Terms',
                    onTap: () => context.push(AppRoutes.terms),
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF1F5F9)),

                  // 5. Log Out
                  _ProfileMenuItem(
                    icon: Icons.logout_rounded,
                    iconColor: const Color(0xFFE53935),
                    iconBgColor: const Color(0xFFFFEEF0),
                    title: 'Log Out',
                    isDestructive: true,
                    versionText: 'v2.4.1',
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Footer Text
            const Text(
              'mnYet Lifestyle & Services • Addis Ababa, Ethiopia',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final String? versionText;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.versionText,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Row(
          children: [
            // Icon in colored squircle
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),

            // Title & optional subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDestructive
                          ? const Color(0xFFE53935)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Optional Badge Pill (e.g. "English")
            if (badgeText != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00796B),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],

            // Version text or Chevron
            if (versionText != null)
              Text(
                versionText!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF94A3B8),
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
