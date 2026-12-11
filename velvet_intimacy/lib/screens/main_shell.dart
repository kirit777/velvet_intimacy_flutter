import 'dart:ui';
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/velvet_app_bar.dart';
import 'couple_mode_screen.dart';
import 'pose_catalog_screen.dart';
import 'random_pose_screen.dart';
import 'wishlist_session_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _tabIndex = 0;
  bool _privacyCurtainActive = false;

  static const _screens = [
    RandomPoseScreen(),
    PoseCatalogScreen(),
    CoupleModeScreen(),
    WishlistSessionScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final appState = AppStateScope.of(context);
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (appState.hideInSwitcher) {
        setState(() => _privacyCurtainActive = true);
      }
      if (state == AppLifecycleState.paused) {
        appState.lockAppIfEnabled();
      }
    } else if (state == AppLifecycleState.resumed) {
      setState(() => _privacyCurtainActive = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const VelvetTopBar(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_tabIndex),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _screens[_tabIndex],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: VelvetColors.surface,
              border: Border(
                top: BorderSide(color: VelvetColors.border, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavTabItem(
                      icon: Icons.casino_outlined,
                      activeIcon: Icons.casino_rounded,
                      label: appState.t('tab_random'),
                      selected: _tabIndex == 0,
                      onTap: () {
                        appState.triggerHaptic();
                        setState(() => _tabIndex = 0);
                      },
                    ),
                    _NavTabItem(
                      icon: Icons.grid_view_outlined,
                      activeIcon: Icons.grid_view_rounded,
                      label: appState.t('tab_poses'),
                      selected: _tabIndex == 1,
                      onTap: () {
                        appState.triggerHaptic();
                        setState(() => _tabIndex = 1);
                      },
                    ),
                    _NavTabItem(
                      icon: Icons.people_outline_rounded,
                      activeIcon: Icons.people_rounded,
                      label: appState.t('tab_couple'),
                      selected: _tabIndex == 2,
                      onTap: () {
                        appState.triggerHaptic();
                        setState(() => _tabIndex = 2);
                      },
                    ),
                    _NavTabItem(
                      icon: Icons.favorite_border_rounded,
                      activeIcon: Icons.favorite_rounded,
                      label: appState.t('tab_wishlist'),
                      selected: _tabIndex == 3,
                      badgeCount: appState.wishlistIds.length,
                      onTap: () {
                        appState.triggerHaptic();
                        setState(() => _tabIndex = 3);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_privacyCurtainActive)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                color: VelvetColors.background.withValues(alpha: 0.92),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.shield_outlined,
                  size: 46,
                  color: VelvetColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? VelvetColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  selected ? activeIcon : icon,
                  size: 21,
                  color: selected
                      ? VelvetColors.primary
                      : VelvetColors.textSecondary,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: VelvetColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? VelvetColors.primary
                    : VelvetColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}