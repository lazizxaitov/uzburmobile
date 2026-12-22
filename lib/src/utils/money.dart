import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';

final class Money {
  static String catalog(
    BuildContext context,
    int amount, {
    required bool from,
  }) {
    final value = uzs(context, amount);
    return from ? AppLocalizations.of(context)!.priceFrom(value) : value;
  }

  static String uzs(BuildContext context, int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final left = s.length - i;
      buf.write(s[i]);
      if (left > 1 && left % 3 == 1) {
        buf.write(' ');
      }
    }
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final currency =
        !{
          '',
          'uzs',
          'сум',
          'so‘m',
          "so'm",
        }.contains(state.currency.trim().toLowerCase())
        ? state.currency.trim()
        : l10n.currencyUzs;
    return '${buf.toString()} $currency';
  }
}
