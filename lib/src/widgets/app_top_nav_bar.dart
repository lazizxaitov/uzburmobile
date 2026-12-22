import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/layout.dart';

class AppTopNavBar extends StatelessWidget {
  const AppTopNavBar({
    super.key,
    required this.title,
    required this.left,
    required this.right,
  });

  final String title;
  final Widget left;
  final Widget right;

  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = AppLayout.horizontalPadding(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          10,
          horizontalPadding,
          8,
        ),
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              SizedBox(width: 44, height: 44, child: left),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(width: 44, height: 44, child: right),
            ],
          ),
        ),
      ),
    );
  }
}

class AppCircleNavButton extends StatelessWidget {
  const AppCircleNavButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.iconColor = AppColors.textMain,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgWhite.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.55),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: iconColor,
          semanticLabel:
              label ?? MaterialLocalizations.of(context).backButtonTooltip,
        ),
      ),
    );
  }
}
