import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class RemoteImage extends StatelessWidget {
  const RemoteImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.filterQuality = FilterQuality.low,
  });

  final String url;
  final BoxFit fit;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return const Center(
        child: Icon(
          Icons.fastfood_rounded,
          color: AppColors.primaryDark,
          size: 32,
        ),
      );
    }
    return Image.network(
      url,
      fit: fit,
      filterQuality: filterQuality,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const Center(
          child: Icon(
            Icons.fastfood_rounded,
            color: AppColors.primaryDark,
            size: 32,
          ),
        );
      },
    );
  }
}
