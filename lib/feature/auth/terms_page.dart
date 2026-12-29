import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/shared/constant/color.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;

    return Scaffold(
      backgroundColor: colors['background'],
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
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'Terms of Service',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'By using mnYet, you agree to these terms. mnYet provides a marketplace '
              'connecting buyers and marketers. Users are responsible for the listings '
              'and transactions conducted through the platform.',
              style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We respect your privacy. Your personal information, such as your full name '
              'and phone number, is securely stored and used strictly for identity '
              'verification and connecting you with other users.',
              style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
