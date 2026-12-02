import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/sample_listings.dart';

/// Listing detail, as in the Stitch design: photo area, name, price in
/// ETB, location and distance, seller with a Contact button, description,
/// opening hours, and a "Message seller" button.
///
/// When [listing] is given (tapped from Home / Explore / Favorites) it
/// is shown. When only a [category] is given (tapped from a category
/// tile) the first sample listing in that category is shown, or a
/// category overview with no price if there is none yet.
class DetailPage extends StatelessWidget {
  final String title;
  final Category? category;
  final Listing? listing;

  const DetailPage({
    super.key,
    required this.title,
    this.category,
    this.listing,
  });

  void _notAvailableYet(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is not available in v1 yet.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Listing> inCategory = category == null
        ? const []
        : sampleListings
              .where((item) => item.category == category!.name)
              .toList();
    final Listing? shown =
        listing ?? (inCategory.isEmpty ? null : inCategory.first);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        title: Text(shown?.name ?? title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
              child: Icon(
                shown?.icon ?? category?.icon ?? Icons.store,
                size: 80,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    shown?.name ?? title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (shown != null) ...[
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  Text(
                    shown.rating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            if (shown != null) ...[
              Text(
                shown.formattedPrice,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${shown.location} · ${shown.distance}',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Text(
                      shown.seller.isNotEmpty
                          ? shown.seller[0].toUpperCase()
                          : '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shown.seller,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Text(
                          'Seller',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _notAvailableYet(context, 'Contact'),
                    child: const Text('Contact'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'About',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(shown.description),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 8),
                  Text(shown.openingHours),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _notAvailableYet(context, 'Messaging'),
                  child: const Text('Message seller'),
                ),
              ),
            ] else ...[
              const Text(
                'Listings in this category will appear here once the '
                'backend provides them.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
