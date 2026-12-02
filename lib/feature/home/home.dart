import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/sample_listings.dart';
import 'package:mnyet/shared/widgets/listing_card.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Find what you need, nearby',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Search shops, services, events…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Chip(
            label: Text('Addis Ababa'),
            avatar: Icon(Icons.location_on, size: 16, color: AppColors.primary),
            backgroundColor: AppColors.surface,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Categories', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: Text(category.name),
                    backgroundColor: AppColors.surface,
                    onPressed: () {
                      context.push(
                        AppRoutes.detailsPath(category.name),
                        extra: category,
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Near you', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...sampleListings
              .take(3)
              .map(
                (listing) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ListingCard(listing: listing),
                ),
              ),
        ],
      ),
    );
  }
}
