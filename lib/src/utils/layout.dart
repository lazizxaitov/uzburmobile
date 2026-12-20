import 'dart:math' as math;

import 'package:flutter/widgets.dart';

final class AppLayout {
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 380;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 430) return 28;
    if (width >= 390) return 24;
    return 18;
  }

  static double gridSpacing(BuildContext context) =>
      isCompact(context) ? 12 : 14;

  static double contentWidth(BuildContext context, {double max = 560}) =>
      math.min(MediaQuery.sizeOf(context).width, max);
}
