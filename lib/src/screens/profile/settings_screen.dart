import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/money.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final current =
        state.locale?.languageCode ??
        Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 16,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.language,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _LangTile(
                  title: l10n.languageRussian,
                  selected: current == 'ru',
                  onTap: () => state.setLocale(const Locale('ru')),
                ),
                const SizedBox(height: 10),
                _LangTile(
                  title: l10n.languageUzbek,
                  selected: current == 'uz',
                  onTap: () => state.setLocale(const Locale('uz')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (state.venueAddress.isNotEmpty ||
              state.workHours.isNotEmpty ||
              state.supportPhone.isNotEmpty ||
              state.minOrderUzs > 0 ||
              state.deliveryFeeUzs > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgWhite,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 16,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.cafeName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (state.venueAddress.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _SettingInfoRow(
                      label: l10n.addressLine,
                      value: state.venueAddress,
                    ),
                  ],
                  if (state.workHours.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _SettingInfoRow(
                      label: l10n.workingHours,
                      value: state.workHours,
                    ),
                  ],
                  if (state.supportPhone.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _SettingInfoRow(
                      label: l10n.supportPhone,
                      value: state.supportPhone,
                    ),
                  ],
                  if (state.minOrderUzs > 0) ...[
                    const SizedBox(height: 10),
                    _SettingInfoRow(
                      label: l10n.minOrder,
                      value: Money.uzs(context, state.minOrderUzs),
                    ),
                  ],
                  if (state.deliveryFeeUzs > 0) ...[
                    const SizedBox(height: 10),
                    _SettingInfoRow(
                      label: l10n.deliveryFee,
                      value: Money.uzs(context, state.deliveryFeeUzs),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SettingInfoRow extends StatelessWidget {
  const _SettingInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMain.withValues(alpha: 0.6),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _LangTile extends StatelessWidget {
  const _LangTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.secondary.withValues(alpha: 0.5)
              : AppColors.bgMain.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, color: AppColors.primaryDark),
          ],
        ),
      ),
    );
  }
}
