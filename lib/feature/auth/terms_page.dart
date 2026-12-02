import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/constant/color.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        title: const Text('Terms & Privacy Policy'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              'Terms of Service',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'By using mnYet, you agree to these terms. mnYet provides a marketplace '
              'connecting buyers and marketers. Users are responsible for the listings '
              'and transactions conducted through the platform.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Privacy Policy',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'We respect your privacy. Your personal information, such as your full name '
              'and phone number, is securely stored and used strictly for identity '
              'verification and connecting you with other users.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
