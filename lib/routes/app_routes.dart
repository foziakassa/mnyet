import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/feature/auth/signin_page.dart';
import 'package:mnyet/feature/auth/terms_page.dart';
import 'package:mnyet/feature/details/detail_page.dart';
import 'package:mnyet/feature/explore/explore_page.dart';
import 'package:mnyet/feature/favorites/favorites_page.dart';
import 'package:mnyet/feature/home/home.dart';
import 'package:mnyet/feature/main_shell/main_shell.dart';
import 'package:mnyet/feature/profile/profile.dart';
import 'package:mnyet/feature/signup/signup.dart';
import 'package:mnyet/feature/splash/splash.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/shared/sample_listings.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String signup = '/signup';
  static const String signin = '/signin';
  static const String terms = '/terms';
  static const String home = '/';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
  static const String explore = '/explore';
  static const String details = '/details/:id';

  /// Helper to generate a typed detail page route.
  ///
  /// [key] is a listing id (for example 'habesha-kemis') when a listing
  /// card is tapped, or a category name (for example 'Cars') when a
  /// category tile is tapped.
  static String detailsPath(String key) =>
      '/details/${Uri.encodeComponent(key)}';

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Builds the detail page for /details/:id.
  ///
  /// Resolution order, so the page is correct with or without an extra:
  /// 1. an extra [Listing] (tapped from Home / Explore / Favorites),
  /// 2. an extra [Category] (tapped from a Home category tile),
  /// 3. a listing whose id matches the path parameter (deep link or
  ///    restored route, where the extra is gone),
  /// 4. a category whose name matches the path parameter (deep link),
  /// 5. a title-only fallback for anything else.
  static Widget _detailPage(GoRouterState state) {
    final key = Uri.decodeComponent(state.pathParameters['id'] ?? '');
    final extra = state.extra;
    if (extra is Listing) {
      return DetailPage(title: extra.name, listing: extra);
    }
    if (extra is Category) {
      return DetailPage(title: extra.name, category: extra);
    }
    for (final listing in sampleListings) {
      if (listing.id == key) {
        return DetailPage(title: listing.name, listing: listing);
      }
    }
    for (final category in categories) {
      if (category.name == key) {
        return DetailPage(title: category.name, category: category);
      }
    }
    return DetailPage(title: key.isEmpty ? 'Details' : key);
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashPage()),
      GoRoute(path: signup, builder: (context, state) => const SignupPage()),
      GoRoute(path: signin, builder: (context, state) => const SigninPage()),
      GoRoute(path: terms, builder: (context, state) => const TermsPage()),
      // The single detail route. It is a top-level route (registered
      // once, here — main also had a nested copy under Home, which is
      // NOT kept, so the path is never registered twice), opened with
      // context.push from Home, Explore and Favorites, so it stacks
      // above the shell and popping it returns to the tab the user
      // came from. DetailPage provides its own Scaffold and AppBar.
      GoRoute(path: details, builder: (context, state) => _detailPage(state)),

      // All app pages (tabs and profile) are configured inside this
      // shell. Every route automatically inherits the Home AppBar and
      // Bottom Navigation Bar. v1 has 4 tabs only: Home, Explore,
      // Favorites, Profile. There is no Chat tab and no Settings tab.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home / Categories
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: home,
                builder: (context, state) => const CategoriesView(),
              ),
            ],
          ),
          // Branch 1: Explore
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: explore,
                builder: (context, state) => const ExplorePage(),
              ),
            ],
          ),
          // Branch 2: Favorites
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: favorites,
                builder: (context, state) => const FavoritesPage(),
              ),
            ],
          ),
          // Branch 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: profile,
                builder: (context, state) => const Profile(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
