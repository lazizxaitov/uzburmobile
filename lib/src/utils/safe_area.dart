import 'package:flutter/widgets.dart';

final class SafeAreaInsets {
  static EdgeInsets viewPadding(BuildContext context) {
    // Uses the root view metrics (not affected by nested MediaQuery changes).
    final view = View.of(context);
    final vp = MediaQueryData.fromView(view).viewPadding;
    return EdgeInsets.fromLTRB(vp.left, vp.top, vp.right, vp.bottom);
  }

  static double bottom(BuildContext context) => viewPadding(context).bottom;
}
