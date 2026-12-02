import 'package:flutter/material.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/sample_listings.dart';
import 'package:mnyet/shared/widgets/listing_card.dart';

/// Favorites screen, as in the Stitch design: saved listing cards, and
/// the empty state "No favorites yet — tap the heart on a listing to
/// save it here." Favorites are in-memory for v1 (see [FavoritesStore]).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: FavoritesStore.savedIds,
      builder: (context, saved, _) {
        final favorites = sampleListings
            .where((listing) => saved.contains(listing.id))
            .toList();
        if (favorites.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: AppColors.muted),
                  SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap the heart on a listing to save it here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ListingCard(listing: favorites[index]),
          ),
        );
      },
    );
  }
}
