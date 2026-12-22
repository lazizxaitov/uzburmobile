import '../../config/app_config.dart';
import 'package:flutter/material.dart';
import '../../theme/page_transitions.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../models/address.dart';
import '../../routing/app_router.dart';
import '../../screens/profile/address_map_picker_screen.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  void _showError(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message ?? AppLocalizations.of(context)!.addressSaveFailed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final addresses = state.addresses;

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text(l10n.deliveryAddresses)),
      floatingActionButton: state.authorized
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () =>
                  _showAddressSheet(context: context, state: state, l10n: l10n),
              icon: const Icon(Icons.add_location_alt_rounded),
              label: Text(l10n.addAddress),
            )
          : null,
      body: !state.authorized
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.loginToGetBonuses,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.login),
                        child: Text(l10n.login),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
              itemCount: addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final address = addresses[index];
                final details = [
                  if (address.entrance.trim().isNotEmpty)
                    '${l10n.entrance}: ${address.entrance.trim()}',
                  if (address.floor.trim().isNotEmpty)
                    '${l10n.floor}: ${address.floor.trim()}',
                ];
                return InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () async {
                    final result = await state.setDefaultAddress(address.id);
                    if (context.mounted && !result.ok) {
                      _showError(context, result.error);
                    }
                  },
                  child: Container(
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                address.title,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (address.isDefault)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  l10n.defaultAddress,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          address.addressLine,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (address.latitude != null &&
                            address.longitude != null) ...[
                          const SizedBox(height: 10),
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: AppConfig.local
                                ? null
                                : () => _openInYandexMaps(
                                    latitude: address.latitude!,
                                    longitude: address.longitude!,
                                  ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.bgSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.map_outlined,
                                    size: 18,
                                    color: AppColors.primaryDeep,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.openInYandexMaps,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDeep,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (details.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            details.join(' • '),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMain.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                          ),
                        ],
                        if (address.comment.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            address.comment,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMain.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => _showAddressSheet(
                                context: context,
                                state: state,
                                l10n: l10n,
                                address: address,
                              ),
                              child: Text(l10n.edit),
                            ),
                            if (!address.isDefault)
                              TextButton(
                                onPressed: () async {
                                  final result = await state.setDefaultAddress(
                                    address.id,
                                  );
                                  if (context.mounted && !result.ok) {
                                    _showError(context, result.error);
                                  }
                                },
                                child: Text(l10n.makeDefault),
                              ),
                            const Spacer(),
                            TextButton(
                              onPressed: () async {
                                final result = await state.removeAddress(
                                  address.id,
                                );
                                if (context.mounted && !result.ok) {
                                  _showError(context, result.error);
                                }
                              },
                              child: Text(
                                l10n.delete,
                                style: const TextStyle(color: AppColors.accent),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showAddressSheet({
    required BuildContext context,
    required AppState state,
    required AppLocalizations l10n,
    Address? address,
  }) async {
    final titleController = TextEditingController(text: address?.title ?? '');
    final lineController = TextEditingController(
      text: address?.addressLine ?? '',
    );
    final entranceController = TextEditingController(
      text: address?.entrance ?? '',
    );
    final floorController = TextEditingController(text: address?.floor ?? '');
    final commentController = TextEditingController(
      text: address?.comment ?? '',
    );
    var makeDefault = address?.isDefault ?? state.addresses.isEmpty;
    double? latitude = address?.latitude;
    double? longitude = address?.longitude;

    var saving = false;
    String? saveError;
    ModalRoute<dynamic>? route;
    await showModalBottomSheet<void>(
      context: context,
      barrierLabel: AppLocalizations.of(context)!.cancel,
      isScrollControlled: true,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        route = ModalRoute.of(sheetContext);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(hintText: l10n.addressTitle),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: lineController,
                    decoration: InputDecoration(hintText: l10n.addressLine),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDeep,
                        side: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: AppConfig.local
                          ? null
                          : () async {
                              final result = await Navigator.of(context)
                                  .push<AddressMapSelection>(
                                    AppPageRoute(
                                      builder: (_) => AddressMapPickerScreen(
                                        initialLatitude: latitude,
                                        initialLongitude: longitude,
                                      ),
                                    ),
                                  );
                              if (result == null || !context.mounted) return;
                              lineController.text = result.addressLine;
                              setModalState(() {
                                latitude = result.latitude;
                                longitude = result.longitude;
                              });
                            },
                      icon: const Icon(Icons.location_on_rounded),
                      label: Text(l10n.findAddressOnMap),
                    ),
                  ),
                  if (latitude != null && longitude != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${l10n.coordinates}: ${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMain.withValues(alpha: 0.56),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: entranceController,
                          decoration: InputDecoration(hintText: l10n.entrance),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: floorController,
                          decoration: InputDecoration(hintText: l10n.floor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    decoration: InputDecoration(hintText: l10n.comment),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: makeDefault,
                    activeThumbColor: AppColors.primary,
                    onChanged: (value) =>
                        setModalState(() => makeDefault = value),
                    title: Text(l10n.makeDefault),
                  ),
                  if (saveError != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        saveError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              if (lineController.text.trim().isEmpty) {
                                setModalState(
                                  () => saveError = l10n.addressRequired,
                                );
                                return;
                              }
                              FocusScope.of(context).unfocus();
                              setModalState(() {
                                saving = true;
                                saveError = null;
                              });
                              final nextAddress = Address(
                                id:
                                    address?.id ??
                                    DateTime.now().microsecondsSinceEpoch
                                        .toString(),
                                title: titleController.text.trim().isEmpty
                                    ? l10n.addressTitle
                                    : titleController.text.trim(),
                                addressLine: lineController.text.trim(),
                                entrance: entranceController.text.trim(),
                                floor: floorController.text.trim(),
                                comment: commentController.text.trim(),
                                isDefault: makeDefault,
                                latitude: latitude,
                                longitude: longitude,
                              );
                              final result = address == null
                                  ? await state.addAddress(nextAddress)
                                  : await state.updateAddress(nextAddress);
                              if (!context.mounted) return;
                              if (!result.ok) {
                                setModalState(() {
                                  saving = false;
                                  saveError =
                                      result.error ?? l10n.addressSaveFailed;
                                });
                                return;
                              }
                              if (route?.isCurrent == true) {
                                Navigator.of(sheetContext).pop();
                              }
                            },
                      child: saving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    await route?.completed;
    for (final controller in [
      titleController,
      lineController,
      entranceController,
      floorController,
      commentController,
    ]) {
      controller.dispose();
    }
  }

  Future<void> _openInYandexMaps({
    required double latitude,
    required double longitude,
  }) async {
    final appUri = Uri.parse(
      'yandexmaps://maps.yandex.ru/?pt=$longitude,$latitude',
    );
    final webUri = Uri.parse('https://yandex.ru/maps/?pt=$longitude,$latitude');
    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
      return;
    }
    await launchUrl(webUri, mode: LaunchMode.externalApplication);
  }
}
