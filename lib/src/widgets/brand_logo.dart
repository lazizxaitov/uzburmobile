import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 84, this.iconOnly = false});

  final double height;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final asset = iconOnly
        ? 'assets/branding/uzbur_app_icon.png'
        : 'assets/branding/uzbur_logo.png';
    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
