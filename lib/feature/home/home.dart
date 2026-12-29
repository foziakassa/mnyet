import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/domain/bloc/category_bloc.dart';
import 'package:mnyet/domain/bloc/category_event.dart';
import 'package:mnyet/domain/bloc/category_state.dart';
import 'package:mnyet/domain/model/category_model.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/color.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const CategoriesRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshCategories() async {
    final bloc = context.read<CategoryBloc>();
    final completed = bloc.stream.firstWhere((s) => !s.isLoadingCategories);
    bloc.add(const CategoriesRequested());
    await completed;
  }

  List<CategoryModel> _filterCategories(List<CategoryModel> categories) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return categories;
    return categories.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;

    return Container(
      color: colors['background'],
      child: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          final allCategories = state.categories;
          final filteredCategories = _filterCategories(allCategories);
          final isLoading = state.isLoadingCategories;
          final errorMessage = state.errorMessage;

          return RefreshIndicator(
            onRefresh: _refreshCategories,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (isLoading && allCategories.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),

                // Hero Headline & Subtitle
                const Text(
                  'Explore local services',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Trusted businesses across Sululta & Addis Ababa.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 14),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search salons, cafés, mechanics...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(
                                Icons.close,
                                color: Color(0xFF64748B),
                                size: 20,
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
                const SizedBox(height: 18),

                // Browse Categories Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Browse Categories',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${filteredCategories.length} ${filteredCategories.length == 1 ? 'category' : 'categories'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (isLoading && allCategories.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (errorMessage != null && allCategories.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: primary,
                          ),
                          onPressed: () => context.read<CategoryBloc>().add(
                            const CategoriesRequested(),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (filteredCategories.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 64),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_outlined,
                          size: 46,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _searchQuery.trim().isNotEmpty
                              ? 'No categories matching "$_searchQuery"'
                              : 'No categories available',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.08,
                        ),
                    itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = filteredCategories[index];
                      return _CategoryGridCard(
                        category: category,
                        index: index,
                        primary: primary,
                        onTap: () {
                          context.go(
                            AppRoutes.detailsPath(category.name),
                            extra: category,
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CategoryGridCard extends StatelessWidget {
  const _CategoryGridCard({
    required this.category,
    required this.index,
    required this.primary,
    required this.onTap,
  });

  final CategoryModel category;
  final int index;
  final Color primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isSlateFeatured = index == 0;
    final bool isMintFeatured = index == 1;
    final bool isFeatured = isSlateFeatured || isMintFeatured;

    final Color cardBg = isSlateFeatured
        ? const Color(0xFFDDE3EC)
        : (isMintFeatured ? const Color(0xFFA7F0E3) : Colors.white);
    final Color iconBoxBg = isFeatured ? Colors.white : const Color(0xFFF1F5F9);
    final Color iconColor = isMintFeatured
        ? const Color(0xFF0F766E)
        : primary;
    final Color titleColor = isMintFeatured
        ? const Color(0xFF0F3D3E)
        : const Color(0xFF0F172A);
    final Color subtitleColor = isMintFeatured
        ? const Color(0xFF0F766E)
        : const Color(0xFF64748B);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: isFeatured
            ? null
            : Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: iconBoxBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        categoryIcon(category.name),
                        size: 22,
                        color: iconColor,
                      ),
                    ),
                    const Spacer(),
                    if (category.listingCount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isFeatured ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${category.listingCount}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                if (category.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    category.description.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
