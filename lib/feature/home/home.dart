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
          Row(
            children: [
              const Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search shops, services, events…',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                label: const Text('Addis Ababa'),
                avatar: const Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.primary,
                ),
                backgroundColor: AppColors.surface,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Categories',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    context.go(
                      AppRoutes.detailsPath(category.name),
                      extra: category,
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(category.icon, size: 48, color: AppColors.primary),
                      const SizedBox(height: 12),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
