import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppBackdrop extends StatelessWidget {
  const AppBackdrop({
    super.key,
    required this.child,
    this.topGlowAlignment = Alignment.topCenter,
  });

  final Widget child;
  final Alignment topGlowAlignment;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.bgMain, AppColors.bgSoft],
              ),
            ),
          ),
        ),
        Positioned(
          top: -110,
          left: topGlowAlignment.x < 0 ? -90 : null,
          right: topGlowAlignment.x >= 0 ? -90 : null,
          child: IgnorePointer(
            child: Container(
              width: 240,
              height: 240,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.glow, Colors.transparent],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          right: -120,
          child: IgnorePointer(
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.glowSoft, Colors.transparent],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
