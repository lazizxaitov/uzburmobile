import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../models/customer_order.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';

class RepeatOrderButton extends StatefulWidget {
  const RepeatOrderButton(this.order, {super.key});
  final CustomerOrder order;
  @override
  State<RepeatOrderButton> createState() => _RepeatOrderButtonState();
}

class _RepeatOrderButtonState extends State<RepeatOrderButton> {
  bool _busy = false;
  Future<void> _repeat() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await AppStateScope.of(context).repeatOrder(
        widget.order,
        language: Localizations.localeOf(context).languageCode,
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (result.ok) {
        await Navigator.of(context).pushNamed(AppRoutes.cart);
      } else if (result.error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(result.error!)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: _busy || widget.order.items.isEmpty ? null : _repeat,
    icon: _busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.replay_rounded, size: 18),
    label: Text(AppLocalizations.of(context)!.repeatOrder),
  );
}
