import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/widgets/app_bottom_nav_bar.dart';

class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    final bool isRootTab =
        location == AppRoutes.home ||
        location == AppRoutes.explore ||
        location == AppRoutes.favorites ||
        location == AppRoutes.profile;
    final bool isProfile = location == AppRoutes.profile;
    final bool canPop = !isRootTab || context.canPop();

    return Scaffold(
      appBar: AppBar(
        leading: isProfile
            ? IconButton(
                // White on the primary app bar — the old code used
                // the primary colour here, so the arrow was invisible.
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
              )
            : (canPop
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.home);
                        }
                      },
                    )
                  : null),
        title: const Text(
          'mnYet',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: isProfile
            ? [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notifications are not available yet.'),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.account_circle, color: Colors.white),
                  iconSize: 32,
                  onPressed: () {
                    context.go(AppRoutes.profile);
                  },
                ),
                const SizedBox(width: 8),
              ],
      ),
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
