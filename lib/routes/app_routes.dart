import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/feature/auth/signin_page.dart';
import 'package:mnyet/feature/auth/terms_page.dart';
import 'package:mnyet/feature/details/detail_page.dart';
import 'package:mnyet/feature/home/home.dart';
import 'package:mnyet/feature/main_shell/main_shell.dart';
import 'package:mnyet/feature/post/create_post_page.dart';
import 'package:mnyet/feature/profile/edit_profile_page.dart';
import 'package:mnyet/feature/profile/profile.dart';
import 'package:mnyet/feature/signup/signup.dart';
import 'package:mnyet/feature/splash/splash.dart';
import 'package:mnyet/domain/model/category_model.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String signup = '/signup';
  static const String signin = '/signin';
  static const String terms = '/terms';
  static const String home = '/';
  static const String chat = '/chat';
  static const String favorites = '/favorites';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String explore = '/explore';
  static const String post = '/post';
  static const String details = '/details/:name';

  /// Helper to generate a typed detail page route
  static String detailsPath(String name) =>
      '/details/${Uri.encodeComponent(name)}';

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: signup,
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: signin,
        builder: (context, state) => const SigninPage(),
      ),
      GoRoute(
        path: terms,
        builder: (context, state) => const TermsPage(),
      ),
      GoRoute(
        path: editProfile,
        builder: (context, state) => const EditProfilePage(),
      ),

      // All app pages (tabs, details, profile, future pages) are configured inside this shell.
      // Every route automatically inherits the Home AppBar and Bottom Navigation Bar.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home / Categories & nested detail/profile pages
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: home,
                builder: (context, state) => const CategoriesView(),
                routes: [
                  GoRoute(
                    path: 'details/:name', // /details/:name
                    builder: (context, state) {
                      final name = state.pathParameters['name'] ?? 'Details';
                      final category = state.extra as CategoryModel?;
                      return DetailPage(title: name, category: category);
                    },
                  ),
                  GoRoute(
                    path: 'profile', // /profile
                    builder: (context, state) => const Profile(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: explore,
                builder: (context, state) =>
                    const Center(child: Text('explor Screen')),
              ),
            ],
          ),
          // Branch 1: Chat
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: chat,
                builder: (context, state) =>
                    const Center(child: Text('Chat Screen')),
              ),
            ],
          ),

          // Branch 2: Favorites
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: favorites,
                builder: (context, state) =>
                    const Center(child: Text('Favorites Screen')),
              ),
            ],
          ),

          // Branch 4: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: settings,
                builder: (context, state) => const Profile(),
              ),
            ],
          ),

          // Branch 5: Seller Post
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: post,
                builder: (context, state) => const CreatePostPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
