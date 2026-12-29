import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mnyet/domain/bloc/category_bloc.dart';
import 'package:mnyet/domain/bloc/listing_bloc.dart';
import 'package:mnyet/domain/bloc/listing_event.dart';
import 'package:mnyet/domain/bloc/listing_state.dart';
import 'package:mnyet/domain/model/category_model.dart';
import 'package:mnyet/domain/model/listing_model.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/color.dart';

final ValueNotifier<bool> listingsMapViewNotifier = ValueNotifier<bool>(false);

enum _ListingFilter { all, openNow, sululta, addisAbaba }

class DetailPage extends StatefulWidget {
  final String title;
  final CategoryModel? category;

  const DetailPage({
    super.key,
    required this.title,
    this.category,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static const int _pageLimit = 20;
  static const LatLng _defaultMapCenter = LatLng(9.1800, 38.7578);

  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoriteIds = {};
  CategoryModel? _resolvedCategory;
  String _searchQuery = '';
  _ListingFilter _activeFilter = _ListingFilter.all;

  @override
  void initState() {
    super.initState();
    listingsMapViewNotifier.value = false;
    _resolvedCategory = _findCategory();
    if (_resolvedCategory != null && _resolvedCategory!.id.isNotEmpty) {
      context.read<ListingBloc>().add(
        ListingsByCategoryRequested(
          categoryId: _resolvedCategory!.id,
          isActive: true,
          page: 1,
          limit: _pageLimit,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  CategoryModel? _findCategory() {
    if (widget.category != null) return widget.category;
    final categories = context.read<CategoryBloc>().state.categories;
    for (final cat in categories) {
      if (cat.name.toLowerCase() == widget.title.toLowerCase()) {
        return cat;
      }
    }
    return null;
  }

  Future<void> _refresh() async {
    final categoryId = _resolvedCategory?.id;
    if (categoryId == null || categoryId.isEmpty) return;

    final bloc = context.read<ListingBloc>();
    final completed = bloc.stream.firstWhere((s) => !s.isLoadingListings);
    bloc.add(
      ListingsByCategoryRequested(
        categoryId: categoryId,
        isActive: true,
        page: 1,
        limit: _pageLimit,
      ),
    );
    await completed;
  }

  void _loadMore(int nextPage) {
    final categoryId = _resolvedCategory?.id;
    if (categoryId == null || categoryId.isEmpty) return;

    context.read<ListingBloc>().add(
      ListingsByCategoryRequested(
        categoryId: categoryId,
        isActive: true,
        page: nextPage,
        limit: _pageLimit,
      ),
    );
  }

  List<ListingModel> _applyFilters(List<ListingModel> listings) {
    final q = _searchQuery.trim().toLowerCase();
    return listings.where((listing) {
      switch (_activeFilter) {
        case _ListingFilter.all:
          break;
        case _ListingFilter.openNow:
          if (!listing.isActive) return false;
        case _ListingFilter.sululta:
          if (!listing.serviceLocation.toLowerCase().contains('sululta')) {
            return false;
          }
        case _ListingFilter.addisAbaba:
          if (!listing.serviceLocation.toLowerCase().contains('addis')) {
            return false;
          }
      }

      if (q.isEmpty) return true;
      final matchesText =
          listing.name.toLowerCase().contains(q) ||
          listing.description.toLowerCase().contains(q) ||
          listing.serviceLocation.toLowerCase().contains(q);
      final matchesService = listing.services.any(
        (s) => s.name.toLowerCase().contains(q),
      );
      return matchesText || matchesService;
    }).toList();
  }

  LatLng? _extractLatLng(ListingModel listing) {
    final details = listing.serviceLocationDetails;
    if (details is Map<String, dynamic>) {
      final lat = (details['latitude'] ?? details['lat']) as num?;
      final lng =
          (details['longitude'] ?? details['lng'] ?? details['lon']) as num?;
      if (lat != null && lng != null) {
        return LatLng(lat.toDouble(), lng.toDouble());
      }
    }
    return null;
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
  }

  void _showListingDetail(BuildContext context, ListingModel listing) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors['background'],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ListingDetailSheet(listing: listing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;
    final category = _resolvedCategory;
    final displayTitle = category?.name.isNotEmpty == true
        ? category!.name
        : widget.title;

    return Container(
      color: colors['background'],
      child: BlocBuilder<ListingBloc, ListingState>(
        builder: (context, state) {
          final isSameCategory =
              category != null && state.activeCategoryId == category.id;
          final allListings = isSameCategory
              ? state.listings
              : const <ListingModel>[];
          final filteredListings = _applyFilters(allListings);
          final isLoading = isSameCategory && state.isLoadingListings;
          final isLoadingMore = isSameCategory && state.isLoadingMore;
          final errorMessage = isSameCategory
              ? state.listingsErrorMessage
              : null;

          if (category == null || category.id.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Category details unavailable.',
                  style: TextStyle(fontSize: 15, color: Color(0xFF64748B)),
                ),
              ),
            );
          }

          return Column(
            children: [
              // Category header, search bar & filter chips
              Container(
                width: double.infinity,
                color: colors['background'],
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDE3EC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            categoryIcon(displayTitle),
                            color: primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              if (category.description.trim().isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  category.description.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFA7F0E3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${filteredListings.length} shown',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F4C4C),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Search bar
                    Container(
                      decoration: BoxDecoration(
                        color: colors['background'],
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText:
                              'Search ${displayTitle.toLowerCase()}, Sululta...',
                          hintStyle: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close,
                                    size: 20,
                                    color: Color(0xFF64748B),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : Icon(Icons.search, color: primary, size: 22),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Filter chips
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _FilterChipPill(
                            label: 'All',
                            selected: _activeFilter == _ListingFilter.all,
                            primary: primary,
                            onTap: () => setState(
                              () => _activeFilter = _ListingFilter.all,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipPill(
                            label: 'Open Now',
                            selected: _activeFilter == _ListingFilter.openNow,
                            primary: primary,
                            onTap: () => setState(
                              () => _activeFilter = _ListingFilter.openNow,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipPill(
                            label: 'Sululta',
                            selected: _activeFilter == _ListingFilter.sululta,
                            primary: primary,
                            onTap: () => setState(
                              () => _activeFilter = _ListingFilter.sululta,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipPill(
                            label: 'Addis Ababa',
                            selected:
                                _activeFilter == _ListingFilter.addisAbaba,
                            primary: primary,
                            onTap: () => setState(
                              () => _activeFilter = _ListingFilter.addisAbaba,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (isLoading && allListings.isNotEmpty)
                const LinearProgressIndicator(minHeight: 2),

              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: listingsMapViewNotifier,
                  builder: (context, isMapView, _) {
                    if (isMapView) {
                      return _buildMapView(
                        context: context,
                        primary: primary,
                        listings: filteredListings,
                      );
                    }
                    return _buildBody(
                      context: context,
                      primary: primary,
                      allCount: allListings.length,
                      listings: filteredListings,
                      isLoading: isLoading,
                      isLoadingMore: isLoadingMore,
                      hasMore: isSameCategory && state.hasMore,
                      currentPage: state.currentPage,
                      errorMessage: errorMessage,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapView({
    required BuildContext context,
    required Color primary,
    required List<ListingModel> listings,
  }) {
    final markers = <Marker>{};
    LatLng initialTarget = _defaultMapCenter;

    for (final listing in listings) {
      final pos = _extractLatLng(listing);
      if (pos != null) {
        if (markers.isEmpty) initialTarget = pos;
        markers.add(
          Marker(
            markerId: MarkerId(listing.id),
            position: pos,
            infoWindow: InfoWindow(
              title: listing.name,
              snippet: listing.serviceLocation,
              onTap: () => _showListingDetail(context, listing),
            ),
          ),
        );
      }
    }

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: initialTarget,
            zoom: 12,
          ),
          markers: markers,
          myLocationButtonEnabled: false,
        ),
        if (listings.isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: SizedBox(
              height: 126,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: listings.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final listing = listings[index];
                  return GestureDetector(
                    onTap: () => _showListingDetail(context, listing),
                    child: Container(
                      width: 270,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors['background'],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            listing.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  listing.serviceLocation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            _ListingCard.summaryPriceRange(listing),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required Color primary,
    required int allCount,
    required List<ListingModel> listings,
    required bool isLoading,
    required bool isLoadingMore,
    required bool hasMore,
    required int currentPage,
    required String? errorMessage,
  }) {
    if (isLoading && allCount == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && allCount == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87, fontSize: 14),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: primary),
                onPressed: _refresh,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (listings.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 110),
            const Icon(
              Icons.storefront_outlined,
              size: 52,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                allCount > 0
                    ? 'No matching listings found'
                    : 'No listings found in this category',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: listings.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          if (index >= listings.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primary,
                          side: BorderSide(color: primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _loadMore(currentPage + 1),
                        child: const Text('Load More'),
                      ),
              ),
            );
          }

          final listing = listings[index];
          return _ListingCard(
            listing: listing,
            primary: primary,
            isFavorite: _favoriteIds.contains(listing.id),
            onToggleFavorite: () => _toggleFavorite(listing.id),
            onTap: () => _showListingDetail(context, listing),
            onCallTap: () => _showListingDetail(context, listing),
            onMessageTap: () => context.go(AppRoutes.chat),
          );
        },
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : colors['background'],
          borderRadius: BorderRadius.circular(10),
          border: selected
              ? null
              : Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.primary,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
    required this.onCallTap,
    required this.onMessageTap,
  });

  final ListingModel listing;
  final Color primary;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;
  final VoidCallback onCallTap;
  final VoidCallback onMessageTap;

  String? get _coverImageUrl {
    if (listing.imageUrl != null && listing.imageUrl!.trim().isNotEmpty) {
      return listing.imageUrl!.trim();
    }
    if (listing.images.isNotEmpty && listing.images.first.url.isNotEmpty) {
      return listing.images.first.url;
    }
    return null;
  }

  static String summaryPriceRange(ListingModel listing) {
    if (listing.services.isEmpty) return 'Price on request';

    num minVal = listing.services.first.minPrice;
    num maxVal = listing.services.first.maxPrice;
    String currency = listing.services.first.currency.isNotEmpty
        ? listing.services.first.currency
        : 'ETB';

    for (final s in listing.services) {
      if (s.minPrice < minVal) minVal = s.minPrice;
      if (s.maxPrice > maxVal) maxVal = s.maxPrice;
    }

    if (minVal == maxVal) return '$minVal $currency';
    return '$minVal - $maxVal $currency';
  }

  @override
  Widget build(BuildContext context) {
    final coverUrl = _coverImageUrl;

    return Container(
      decoration: BoxDecoration(
        color: colors['background'],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover Image + Favorite button
              Stack(
                children: [
                  SizedBox(
                    height: 185,
                    width: double.infinity,
                    child: coverUrl != null
                        ? Image.network(
                            coverUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imageFallback(),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: const Color(0xFFF1F5F9),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                          )
                        : _imageFallback(),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: onToggleFavorite,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 19,
                          color: isFavorite
                              ? const Color(0xFFE53935)
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Verified + Badge
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  listing.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              if (listing.isActive) ...[
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified,
                                  size: 17,
                                  color: Color(0xFF0F766E),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (listing.services.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFA7F0E3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${listing.services.length} ${listing.services.length == 1 ? 'service' : 'services'}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F4C4C),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    if (listing.serviceLocation.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              listing.serviceLocation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    if (listing.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        listing.description.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF475569),
                          height: 1.38,
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 10),

                    // Price Range + Call & Message Buttons
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            summaryPriceRange(listing),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: onCallTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0F172A),
                            side: const BorderSide(color: Color(0xFFD0D7DE)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.call_outlined, size: 15),
                          label: const Text(
                            'Call',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton.icon(
                          onPressed: onMessageTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.chat_bubble_outline, size: 14),
                          label: const Text(
                            'Message',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(
          Icons.storefront_outlined,
          size: 46,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }
}

class _ListingDetailSheet extends StatelessWidget {
  const _ListingDetailSheet({required this.listing});

  final ListingModel listing;

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;
    final imageUrls = <String>[
      for (final img in listing.images)
        if (img.url.isNotEmpty) img.url,
      if (listing.images.isEmpty &&
          listing.imageUrl != null &&
          listing.imageUrl!.isNotEmpty)
        listing.imageUrl!,
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (imageUrls.isNotEmpty) ...[
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: imageUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        imageUrls[index],
                        width: imageUrls.length == 1
                            ? MediaQuery.of(context).size.width - 40
                            : 260,
                        height: 190,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                listing.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              if (listing.serviceLocation.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        listing.serviceLocation,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (listing.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  listing.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF334155),
                    height: 1.45,
                  ),
                ),
              ],
              if (listing.services.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'Services & Price Range',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                ...listing.services.map(
                  (service) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            service.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        Text(
                          '${service.minPrice} - ${service.maxPrice} ${service.currency}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
