import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mnyet/domain/bloc/auth_bloc.dart';
import 'package:mnyet/domain/bloc/auth_event.dart';
import 'package:mnyet/domain/bloc/auth_state.dart';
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
  String _selectedCity = 'Sululta';
  static const List<String> _cities = ['Sululta', 'Addis Ababa', 'All Cities'];

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const AuthCheckRequested());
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
    final primary = colors['primary']!;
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

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final bool isSeller = authState.isSeller;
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
            backgroundColor: const Color(0xFFEEF2F6),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: Color(0xFFDCE3EA)),
            ),
            leading: canPop && !isProfile
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF0F172A),
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.home);
                      }
                    },
                  )
                : null,
            title: const Text(
              'mnYet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
                letterSpacing: -0.4,
              ),
            ),
            actions: isProfile
                ? [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFFDDE4EC),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Color(0xFF0F172A),
                              size: 21,
                            ),
                            onPressed: () {},
                          ),
                        ),
                        Positioned(
                          top: 7,
                          right: 7,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                  ]
                : [
                    PopupMenuButton<String>(
                      onSelected: (city) => setState(() => _selectedCity = city),
                      itemBuilder: (context) => _cities
                          .map(
                            (city) => PopupMenuItem<String>(
                              value: city,
                              child: Text(city),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFA7F0E3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: Color(0xFF0F4C4C),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _selectedCity,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F4C4C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.profile),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDDE4EC),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: Color(0xFF0F172A),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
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
