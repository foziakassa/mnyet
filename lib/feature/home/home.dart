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
          const Text(
            'Find what you need, nearby',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Search shops, services, events…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          const Chip(
            label: Text('Addis Ababa'),
            avatar: Icon(Icons.location_on, size: 16, color: AppColors.primary),
            backgroundColor: AppColors.surface,
          ),
          const SizedBox(height: 20),
          const Text(
            'Categories',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 20),
          const Text(
            'Near you',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...sampleListings
              .take(3)
              .map(
                (listing) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ListingCard(listing: listing),
                ),
              ),
        ],
      ),
    );
  }
}
