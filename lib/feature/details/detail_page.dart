import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/color.dart';

class DetailPage extends StatelessWidget {
  final String title;
  final Category? category;

  const DetailPage({
    super.key,
    required this.title,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (category != null) ...[
              Icon(
                category!.icon,
                size: 80,
                color: colors['primary'],
              ),
              const SizedBox(height: 16),
            ],
            Text(
              title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Details page for $title',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.home);
                }
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Categories'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors['primary'],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
