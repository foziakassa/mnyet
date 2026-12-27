import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mnyet/domain/model/user_model.dart';
import 'package:mnyet/repository/token_storage.dart';
import 'package:mnyet/repository/user.dart';
import 'package:mnyet/routes/app_routes.dart';
import 'package:mnyet/shared/constant/color.dart';
import 'package:mnyet/shared/widgets/app_bottom_nav_bar.dart';

class MainShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    _checkUserProfile();
  }

  Future<void> _checkUserProfile() async {
    final hasToken = await TokenStorage.hasToken();
    if (!hasToken) return;
    try {
      await userRepository.fetchMe();
    } catch (_) {
      // Fall back to cached user profile if offline or request fails
    }
  }

  int _visualIndexForBranch(int branchIndex, bool isSeller) {
    if (!isSeller) {
      return branchIndex == 5 ? 0 : branchIndex;
    }
    switch (branchIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 5:
        return 2;
      case 2:
        return 3;
      case 3:
        return 4;
      case 4:
        return 5;
      default:
        return 0;
    }
  }

  int _branchIndexForVisual(int visualIndex, bool isSeller) {
    if (!isSeller) {
      return visualIndex;
    }
    switch (visualIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 2:
        return 5;
      case 3:
        return 2;
      case 4:
        return 3;
      case 5:
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    final bool isRootTab =
        location == AppRoutes.home ||
        location == AppRoutes.explore ||
        location == AppRoutes.post ||
        location == AppRoutes.chat ||
        location == AppRoutes.favorites ||
        location == AppRoutes.settings;
    final bool isProfile =
        location == AppRoutes.profile || location == AppRoutes.settings;
    final bool canPop = !isRootTab || context.canPop();

    return ValueListenableBuilder<UserModel?>(
      valueListenable: userRepository.userNotifier,
      builder: (context, user, _) {
        final bool isSeller = user?.isSeller ?? false;
        final int branchIndex = widget.navigationShell.currentIndex;
        final int navIndex = _visualIndexForBranch(branchIndex, isSeller);

        if (!isSeller && branchIndex == 5) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              widget.navigationShell.goBranch(0, initialLocation: true);
            }
          });
        }

        return Scaffold(
          backgroundColor: colors['background'],
          appBar: AppBar(
            backgroundColor: colors['primary'],
            elevation: 0,
            leading: isProfile
                ? IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: colors['primary'],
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
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.home);
                            }
                          },
                        )
                      : null),
            title: Text(
              'mnYet',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: GoogleFonts.islandMoments().fontFamily,
              ),
            ),
            actions: isProfile
                ? [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors['primary'],
                        shape: BoxShape.circle,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            onPressed: () {},
                          ),
                          Positioned(
                            top: 7,
                            right: 7,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFB300),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                  ]
                : [
                    IconButton(
                      icon: const Icon(
                        Icons.account_circle,
                        color: Colors.white,
                      ),
                      iconSize: 32,
                      onPressed: () {
                        context.go(AppRoutes.profile);
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
          ),
          body: widget.navigationShell,
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: navIndex,
            isSeller: isSeller,
            onTap: (visualIndex) {
              final targetBranch = _branchIndexForVisual(visualIndex, isSeller);
              widget.navigationShell.goBranch(
                targetBranch,
                initialLocation: targetBranch == branchIndex,
              );
            },
          ),
        );
      },
    );
  }
}
