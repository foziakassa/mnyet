import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mnyet/domain/bloc/category_bloc.dart';
import 'package:mnyet/domain/bloc/listing_bloc.dart';
import 'package:mnyet/domain/bloc/listing_event.dart';
import 'package:mnyet/domain/bloc/listing_state.dart';
import 'package:mnyet/domain/model/category_model.dart';
import 'package:mnyet/domain/model/listing_model.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/shared/constant/color.dart';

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
  CategoryModel? _resolvedCategory;

  @override
  void initState() {
    super.initState();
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

  void _showListingDetail(BuildContext context, ListingModel listing) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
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
      color: const Color(0xFFF8FAFC),
      child: BlocBuilder<ListingBloc, ListingState>(
        builder: (context, state) {
          final isSameCategory =
              category != null && state.activeCategoryId == category.id;
          final listings = isSameCategory
              ? state.listings
              : const <ListingModel>[];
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
              // Category header banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        categoryIcon(displayTitle),
                        color: primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (category.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              category.description.trim(),
                              maxLines: 2,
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
                    if (!isLoading)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${listings.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              if (isLoading && listings.isNotEmpty)
                const LinearProgressIndicator(minHeight: 2),

              Expanded(
                child: _buildBody(
                  context: context,
                  primary: primary,
                  listings: listings,
                  isLoading: isLoading,
                  isLoadingMore: isLoadingMore,
                  hasMore: isSameCategory && state.hasMore,
                  currentPage: state.currentPage,
                  errorMessage: errorMessage,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required Color primary,
    required List<ListingModel> listings,
    required bool isLoading,
    required bool isLoadingMore,
    required bool hasMore,
    required int currentPage,
    required String? errorMessage,
  }) {
    if (isLoading && listings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && listings.isEmpty) {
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
          children: const [
            SizedBox(height: 140),
            Icon(Icons.storefront_outlined, size: 52, color: Color(0xFF94A3B8)),
            SizedBox(height: 12),
            Center(
              child: Text(
                'No listings found in this category',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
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
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        itemCount: listings.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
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
            onTap: () => _showListingDetail(context, listing),
          );
        },
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.primary,
    required this.onTap,
  });

  final ListingModel listing;
  final Color primary;
  final VoidCallback onTap;

  String? get _coverImageUrl {
    if (listing.imageUrl != null && listing.imageUrl!.trim().isNotEmpty) {
      return listing.imageUrl!.trim();
    }
    if (listing.images.isNotEmpty && listing.images.first.url.isNotEmpty) {
      return listing.images.first.url;
    }
    return null;
  }

  String _formatPriceRange(ListingServiceItemModel service) {
    final currency = service.currency.isNotEmpty ? service.currency : 'ETB';
    if (service.minPrice == service.maxPrice) {
      return '${service.minPrice} $currency';
    }
    return '${service.minPrice} - ${service.maxPrice} $currency';
  }

  @override
  Widget build(BuildContext context) {
    final coverUrl = _coverImageUrl;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
              // Cover Image
              SizedBox(
                height: 170,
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
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        },
                      )
                    : _imageFallback(),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (listing.serviceLocation.trim().isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: primary,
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
                                fontWeight: FontWeight.w500,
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF475569),
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (listing.services.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ...listing.services.take(3).map(
                                (service) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.09),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${service.name} • ${_formatPriceRange(service)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: primary,
                                    ),
                                  ),
                                ),
                              ),
                          if (listing.services.length > 3)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '+${listing.services.length - 3} more',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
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
