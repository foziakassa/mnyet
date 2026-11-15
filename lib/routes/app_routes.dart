import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/feature/home/home.dart';
import 'package:mnyet/feature/main_shell/main_shell.dart';
import 'package:mnyet/feature/profile/profile.dart';

class AppRoutes {
  static const String home = '/';
  static const String chat = '/chat';
  static const String favorites = '/favorites';
  static const String settings = '/settings';
  static const String profile = '/profile';

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: home,
    routes: [
      // Stateful shell route for bottom navigation
      // All branches/child routes rendered here keep the bottom navigation bar
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Tab 0: Home / Categories
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: home,
                builder: (context, state) => const CategoriesView(),
              ),
            ],
          ),

          // Tab 1: Chat
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: chat,
                builder: (context, state) =>
                    const Center(child: Text('Chat Screen')),
              ),
            ],
          ),

          // Tab 2: Favorites
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: favorites,
                builder: (context, state) =>
                    const Center(child: Text('Favorites Screen')),
              ),
            ],
          ),

          // Tab 3: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: settings,
                builder: (context, state) =>
                    const Center(child: Text('Settings Screen')),
              ),
            ],
          ),
        ],
      ),

      // Pages outside the shell: navigation bar is NOT displayed
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: profile,
        builder: (context, state) => const Profile(),
      ),
    ],
  );
}
