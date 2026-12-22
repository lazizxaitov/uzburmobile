import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';

/// Cold start failed. Keep unverified disk entries out of the menu.
class CatalogRetry extends StatefulWidget {
  const CatalogRetry({super.key});

  @override
  State<CatalogRetry> createState() => _CatalogRetryState();
}

class _CatalogRetryState extends State<CatalogRetry> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(l10n.catalogRefreshFailed, textAlign: TextAlign.center),
          TextButton(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    await AppStateScope.of(
                      context,
                    ).loadRemoteCatalog(forceRefresh: true);
                    if (mounted) setState(() => _busy = false);
                  },
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
