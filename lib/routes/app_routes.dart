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
  static const String details = '/details/:name';

  /// Helper to generate a typed detail page route
  static String detailsPath(String name) =>
      '/details/${Uri.encodeComponent(name)}';

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Builds a detail page from the route's extra: a [Listing] from
  /// Home / Explore / Favorites, a [Category] from a category tile,
  /// or just the name in the URL.
  static Widget _detailPage(GoRouterState state) {
    final name = state.pathParameters['name'] ?? 'Details';
    final extra = state.extra;
    if (extra is Listing) {
      return DetailPage(title: extra.name, listing: extra);
    }
    if (extra is Category) {
      return DetailPage(title: extra.name, category: extra);
    }
    return DetailPage(title: name);
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashPage()),
      GoRoute(path: signup, builder: (context, state) => const SignupPage()),
      GoRoute(path: signin, builder: (context, state) => const SigninPage()),
      GoRoute(path: terms, builder: (context, state) => const TermsPage()),
      // Detail page outside the shell tabs, so it can be opened from
      // Home, Explore and Favorites alike.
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
