import 'package:flutter/material.dart';
import 'package:mnyet/shared/constant/app_theme.dart';
import 'package:mnyet/shared/sample_listings.dart';
import 'package:mnyet/shared/widgets/listing_card.dart';

/// Explore screen, as in the Stitch design: search bar, filter chips
/// (All, Shops, Services, Events) and a list of listings. The listings
/// are the sample data in [sampleListings] until the backend provides
/// real listings.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _filter = 'All';
  String _query = '';

  List<Listing> get _visible {
    return sampleListings.where((listing) {
      if (_filter != 'All') {
        final wanted = _filter.endsWith('s')
            ? _filter.substring(0, _filter.length - 1)
            : _filter;
        if (listing.type != wanted) return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return listing.name.toLowerCase().contains(q) ||
          listing.location.toLowerCase().contains(q) ||
          listing.category.toLowerCase().contains(q) ||
          listing.seller.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const filters = ['All', 'Shops', 'Services', 'Events'];
    final visible = _visible;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explore Addis Ababa',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search shops, services, events…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filters.map((filter) {
                final selected = _filter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.text,
                    ),
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (visible.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Text(
                  'No listings match your search yet.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            )
          else
            ...visible.map(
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
