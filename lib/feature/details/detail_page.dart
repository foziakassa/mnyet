import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/domain/model/category_model.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/color.dart';

class DetailPage extends StatelessWidget {
  final String title;
  final CategoryModel? category;

  const DetailPage({
    super.key,
    required this.title,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    final description = category?.description.trim() ?? '';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (category != null) ...[
              Icon(
                categoryIcon(category!.name),
                size: 80,
                color: colors['primary'],
              ),
              const SizedBox(height: 16),
            ],
            Text(
              category?.name.isNotEmpty == true ? category!.name : title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description.isNotEmpty
                  ? description
                  : 'Details page for $title',
              textAlign: TextAlign.center,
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
