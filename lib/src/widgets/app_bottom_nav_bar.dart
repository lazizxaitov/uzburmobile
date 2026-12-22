import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../routing/app_router.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../utils/safe_area.dart';

enum AppBottomTab { home, menu, orders, profile }

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.selectedTab});

  final AppBottomTab selectedTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = SafeAreaInsets.bottom(context);
    final state = AppStateScope.of(context);
    final contentBottom = (bottomInset - 2).clamp(0.0, bottomInset);

    // Visible bar height (without the iOS home-indicator safe area).
    const itemBarHeight = 74.0;
    const bgTopDrop = 10.0;
    final bgHeight = (itemBarHeight - bgTopDrop) + bottomInset;
    return SizedBox(
      height: itemBarHeight + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: bgHeight,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgWhite.withValues(alpha: 0.94),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 28,
                    offset: Offset(0, -6),
                  ),
                ],
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.75),
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: contentBottom,
            height: itemBarHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Item(
                    label: l10n.home,
                    icon: Icons.home_rounded,
                    selected: selectedTab == AppBottomTab.home,
                    onTap: () => _go(context, AppRoutes.home),
                  ),
                  _Item(
                    label: l10n.menu,
                    icon: Icons.menu_rounded,
                    selected: selectedTab == AppBottomTab.menu,
                    onTap: () => _go(context, AppRoutes.menu),
                  ),
                  const SizedBox(width: 70),
                  _Item(
                    label: l10n.orders,
                    icon: Icons.receipt_long_rounded,
                    selected: selectedTab == AppBottomTab.orders,
                    onTap: () => _go(context, AppRoutes.orders),
                  ),
                  _Item(
                    label: l10n.profile,
                    icon: Icons.person_outline_rounded,
                    selected: selectedTab == AppBottomTab.profile,
                    onTap: () => _go(context, AppRoutes.profile),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset + 2,
            child: Center(
              child: _CartFab(
                count: state.cartItemsCount,
                onTap: () {
                  state.loadRemoteCatalog(forceRefresh: true);
                  Navigator.of(context).pushNamed(AppRoutes.cart);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, String route) {
    if (route == AppRoutes.menu || route == AppRoutes.home) {
      AppStateScope.of(context).loadRemoteCatalog(forceRefresh: true);
    }
    final current = ModalRoute.of(context)?.settings.name;
    if (current == route) return;
    Navigator.of(context).pushReplacementNamed(route);
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.primary
        : AppColors.textMain.withValues(alpha: 0.4);
    return InkResponse(
      onTap: onTap,
      radius: 30,
      child: SizedBox(
        width: 62,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: selected ? 26 : 24),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartFab extends StatelessWidget {
  const _CartFab({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.bgWhite, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4D5C4033),
              blurRadius: 22,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Icon(
                Icons.shopping_bag_rounded,
                semanticLabel: AppLocalizations.of(context)!.cart,
                color: Colors.white,
                size: 28,
              ),
            ),
            if (count > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 19,
                  height: 19,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bgWhite, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
