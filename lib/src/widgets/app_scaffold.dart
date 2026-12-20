import 'package:flutter/material.dart';

import 'app_backdrop.dart';
import 'app_bottom_nav_bar.dart';

export 'app_bottom_nav_bar.dart' show AppBottomTab;

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    required this.selectedTab,
    this.backgroundColor,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final AppBottomTab selectedTab;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      extendBody: true,
      appBar: appBar,
      body: AppBackdrop(
        child: Stack(
          children: [
            Positioned.fill(child: body),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppBottomNavBar(selectedTab: selectedTab),
            ),
          ],
        ),
      ),
    );
  }
}
