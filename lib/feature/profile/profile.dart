import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/domain/model/user_model.dart';
import 'package:mnyet/repository/user.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/constant/color.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  bool _isLoading = false;
  bool _amharic = false;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _user = userRepository.currentUser;
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = await userRepository.fetchMe();
      if (mounted) {
        setState(() {
          _user = user;
        });
      }
    } catch (_) {
      // If error (or offline), keep existing cached user
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
            onPressed: () async {
              Navigator.pop(ctx);
              await userRepository.logout();
              if (context.mounted) {
                context.go(AppRoutes.signin);
              }
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user ?? userRepository.currentUser;
    // No invented personal details: when the backend has no user yet,
    // show an initials avatar and prompt to add details instead of a
    // fake name, phone number or example.com email.
    final String fullName = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : '';
    final String phone = user?.phone ?? '';
    final String? email = user?.email;
    final String role = user != null
        ? (user.isSeller ? 'Seller' : 'Buyer')
        : 'Buyer';
    final String initials = fullName.isEmpty
        ? '?'
        : fullName
              .split(' ')
              .where((part) => part.isNotEmpty)
              .take(2)
              .map((part) => part[0].toUpperCase())
              .join();
    final String contactLine = [
      if (phone.isNotEmpty) phone,
      if (email != null && email.isNotEmpty) email,
    ].join(' • ');

    return Scaffold(
      backgroundColor: colors['background'] ?? const Color(0xFFF3F7FA),
      body: RefreshIndicator(
        onRefresh: _fetchProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            children: [
              if (_isLoading && _user == null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: LinearProgressIndicator(),
                ),
              // -----------------------------------------------------------
              // Top Card: User Profile Information
              // -----------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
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
                    // Initials avatar — no photo yet, no stock photo.
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            initials,
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // User Full Name — verified tick only when the
                    // backend says the account is active.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          fullName.isEmpty ? 'Your profile' : fullName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (user?.isActive == true) ...[
                          const SizedBox(width: AppSpacing.sm),
                          const Icon(
                            Icons.verified,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Role Badge
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        role,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    // Phone and Email — only what the account has.
                    Text(
                      contactLine.isEmpty
                          ? 'Add your details in Edit Profile'
                          : contactLine,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Edit Profile button (solid primary, per design)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Edit Profile is not available yet.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text(
                          'Edit Profile',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // -----------------------------------------------------------
              // Bottom Card: Options & Navigation Menu
              // -----------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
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
                    // 1. My Listings
                    _ProfileMenuItem(
                      icon: Icons.storefront_outlined,
                      title: 'My Listings',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('My Listings is not available yet.'),
                          ),
                        );
                      },
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      color: Color(0xFFF1F5F9),
                    ),

                    // 2. Saved Favorites
                    _ProfileMenuItem(
                      icon: Icons.favorite_border,
                      title: 'Saved Favorites',
                      onTap: () => context.go(AppRoutes.favorites),
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      color: Color(0xFFF1F5F9),
                    ),

                    // Language / ቋንቋ — UI toggle only for v1; it does
                    // not translate the whole app yet.
                    _ProfileMenuItem(
                      icon: Icons.translate,
                      title: 'Language / ቋንቋ',
                      subtitle: 'English (US) & አማርኛ',
                      badgeText: _amharic ? 'አማርኛ' : 'English',
                      onTap: () {
                        setState(() => _amharic = !_amharic);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _amharic
                                  ? 'Language set to አማርኛ (app text stays in English for now).'
                                  : 'Language set to English.',
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      color: Color(0xFFF1F5F9),
                    ),

                    // Help & FAQ
                    _ProfileMenuItem(
                      icon: Icons.help_outline,
                      title: 'Help & FAQ',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Help & FAQ is not available yet.'),
                          ),
                        );
                      },
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      color: Color(0xFFF1F5F9),
                    ),

                    // 4. Privacy & Terms
                    _ProfileMenuItem(
                      icon: Icons.lock_outline,
                      title: 'Privacy & Terms',
                      onTap: () => context.push(AppRoutes.terms),
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      color: Color(0xFFF1F5F9),
                    ),

                    // 5. Log Out
                    _ProfileMenuItem(
                      icon: Icons.logout,
                      title: 'Log Out',
                      isDestructive: true,
                      versionText: 'v1.0.0',
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Footer Text
              const Text(
                'mnYet Lifestyle & Services • Addis Ababa, Ethiopia',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final String? versionText;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    this.icon,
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
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: isDestructive
                    ? const Color(0xFFE53935)
                    : colors['primary'],
                size: 22,
              ),
              const SizedBox(width: AppSpacing.md),
            ],

            // Title & optional subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDestructive
                          ? const Color(0xFFE53935)
                          : AppColors.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: TextStyle(color: AppColors.muted)),
                  ],
                ],
              ),
            ),

            // Optional Badge Pill (e.g. "English")
            if (badgeText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],

            // Version text or Chevron
            if (versionText != null)
              Text(
                versionText!,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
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
