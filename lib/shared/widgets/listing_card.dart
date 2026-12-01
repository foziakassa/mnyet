import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/sample_listings.dart';

/// Shared listing card, as in the Stitch design: photo area, name, price
/// in ETB, location / distance, seller and star rating, with a heart to
/// save it to Favorites. There are no real photos yet, so the photo area
/// is a tinted placeholder with the listing's category icon.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.push(AppRoutes.detailsPath(listing.name), extra: listing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  color: AppColors.primary.withValues(alpha: 0.12),
                  child: Icon(listing.icon, size: 56, color: AppColors.primary),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: ValueListenableBuilder<Set<String>>(
                    valueListenable: FavoritesStore.savedIds,
                    builder: (context, saved, _) {
                      final isSaved = saved.contains(listing.id);
                      return CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          onPressed: () => FavoritesStore.toggle(listing.id),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          listing.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(
                        listing.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listing.formattedPrice,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${listing.location} · ${listing.distance}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    'Seller: ${listing.seller}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
