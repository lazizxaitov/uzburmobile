import '../../config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/branch.dart';
import '../../models/cart_selection.dart';
import 'fulfillment_section.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/layout.dart';
import '../../utils/money.dart';
import '../../utils/safe_area.dart';
import '../../widgets/app_backdrop.dart';
import '../../widgets/cart_quantity_control.dart';
import '../../widgets/remote_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../routing/app_router.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _submitting = false;
  String _paymentMethod = 'cash';
  // Последний выбор «Самовывоз / На месте» — чтобы вернуть его при переключении вкладок.
  OrderType _restaurantMode = OrderType.pickup;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppStateScope.of(context);
      if (state.branches.isEmpty) state.loadBranches();
      if (!state.orderType.isDelivery) _restaurantMode = state.orderType;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final items = _resolveItems(state);
    final selectedAddress = state.defaultAddress;
    final horizontalPadding = AppLayout.horizontalPadding(context);
    final subtotal = state.cartSubtotalUzs;
    final isDelivery = state.orderType.isDelivery;
    final minOrderReached = !isDelivery || subtotal >= state.minOrderUzs;
    final paymentAvailability = state.paymentAvailability;
    final paymentMethod = _resolvePaymentMethod(paymentAvailability);
    final canCheckout =
        items.isNotEmpty &&
        (isDelivery ? selectedAddress != null : state.selectedBranch != null) &&
        !_submitting &&
        minOrderReached;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cart),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: AppBackdrop(
        topGlowAlignment: Alignment.topLeft,
        child: items.isEmpty
            ? Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgWhite.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Text(
                      l10n.cartEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              )
            : ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  16,
                  horizontalPadding,
                  120,
                ),
                children: [
                  OrderTypeTabs(
                    inRestaurant: !isDelivery,
                    onChanged: (inRestaurant) => state.setOrderType(
                      inRestaurant ? _restaurantMode : OrderType.delivery,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: isDelivery
                        ? _AddressCard(
                            key: const ValueKey('delivery'),
                            title: selectedAddress?.title ?? l10n.addAddress,
                            subtitle:
                                selectedAddress?.addressLine ??
                                l10n.noAddressSelected,
                            onTap: () =>
                                _showAddressPicker(context, state, l10n),
                          )
                        : Column(
                            key: const ValueKey('restaurant'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BranchPicker(
                                branches: state.branches,
                                selectedId: state.selectedBranch?.id,
                                loading: state.branchesLoading,
                                onSelected: state.selectBranch,
                                onRetry: state.loadBranches,
                              ),
                              const SizedBox(height: 4),
                              DineModeToggle(
                                value: state.orderType,
                                onChanged: (type) {
                                  setState(() => _restaurantMode = type);
                                  state.setOrderType(type);
                                },
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  _OrderMetaCard(
                    subtotal: subtotal,
                    deliveryFee: state.cartDeliveryFeeUzs,
                    total: state.cartTotalUzs,
                    minOrder: state.minOrderUzs,
                    minOrderReached: minOrderReached,
                  ),
                  const SizedBox(height: 12),
                  _PaymentMethodCard(
                    selectedMethod: paymentMethod,
                    availability: paymentAvailability,
                    onChanged: (value) =>
                        setState(() => _paymentMethod = value),
                  ),
                  const SizedBox(height: 12),
                  ...items.map((line) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CartRow(
                        line: line,
                        onAdd: () =>
                            showCartError(context, state.addCartLine(line.key)),
                        onRemove: () => state.removeCartLine(line.key),
                      ),
                    );
                  }),
                ],
              ),
      ),
      bottomSheet: _CheckoutBar(
        disabled: !canCheckout,
        loading: _submitting,
        onTap: () async {
          if (_submitting) return;
          final products = items.map((line) => line.product).toList();
          setState(() => _submitting = true);
          final result = paymentMethod == 'card'
              ? await _payByCard(state, products)
              : await state.placeOrder(products);
          if (!context.mounted) return;
          setState(() => _submitting = false);
          if (!result.ok) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(result.error ?? l10n.orderFailed)),
            );
            return;
          }
          Navigator.of(context).pushReplacementNamed(AppRoutes.orders);
        },
      ),
    );
  }

  String _resolvePaymentMethod(PaymentMethodAvailability availability) {
    if (!availability.cashEnabled && availability.cardEnabled) {
      return 'card';
    }
    if (!availability.cardEnabled && availability.cashEnabled) {
      return 'cash';
    }
    return _paymentMethod;
  }

  List<CartLineView> _resolveItems(AppState state) => state.cartLines;

  Future<OrderPlacementResult> _payByCard(
    AppState state,
    List<Product> products,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    // 1. Определяем филиал по адресу — оплата идёт на его ссылку Payme / Click.
    final resolved = await state.resolveBranchForCheckout();
    if (!resolved.ok) {
      return OrderPlacementResult(ok: false, error: resolved.error);
    }
    final branch = resolved.branch;
    if (branch != null && branch.hasPaymentLinks) {
      if (!mounted) {
        return OrderPlacementResult(ok: false, error: l10n.paymentCancelled);
      }
      final provider = await _showPaymentProviderSheet(branch);
      if (provider == null) {
        return OrderPlacementResult(ok: false, error: l10n.paymentCancelled);
      }
      final result = await state.placeLinkPaymentOrder(
        products,
        provider: provider,
      );
      if (!result.ok) return result;
      final template = provider == 'payme' ? branch.paymeUrl : branch.clickUrl;
      final url = _buildPaymentUrl(
        template,
        amountUzs: result.totalUzs ?? 0,
        orderNumber: result.orderNumber ?? '',
      );
      final uri = Uri.tryParse(url);
      final opened =
          uri != null &&
          !AppConfig.local &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.paymentOpenFailed(branch.name))),
        );
      }
      return result;
    }

    // 2. У филиала нет своих ссылок — общая оплата картой (Plum).
    if (!mounted) {
      return OrderPlacementResult(ok: false, error: l10n.paymentCancelled);
    }
    final cardInput = await _showCardPaymentSheet(state);
    if (cardInput == null) {
      return OrderPlacementResult(ok: false, error: l10n.paymentCancelled);
    }

    final start = await state.startPlumPayment(
      products: products,
      amountUzs: state.cartTotalUzs,
      cardNumber: cardInput.cardNumber,
      expireDate: cardInput.expireDate,
    );
    if (!start.ok || start.session == null) {
      return OrderPlacementResult(
        ok: false,
        error: start.error ?? l10n.paymentFailed,
      );
    }

    if (!context.mounted) {
      return OrderPlacementResult(ok: false, error: l10n.paymentCancelled);
    }
    final otp = await _showOtpSheet(start.otpSentPhone ?? '');
    if (otp == null) {
      return OrderPlacementResult(
        ok: false,
        error: l10n.paymentConfirmCancelled,
      );
    }

    return state.confirmPlumPaymentAndPlaceOrder(
      products: products,
      session: start.session!,
      otp: otp,
    );
  }

  /// Подставляет сумму и номер заказа в ссылку: {amount}, {amount_tiyin}, {order}.
  String _buildPaymentUrl(
    String template, {
    required int amountUzs,
    required String orderNumber,
  }) {
    return template
        .replaceAll('{amount_tiyin}', '${amountUzs * 100}')
        .replaceAll('{amount}', '$amountUzs')
        .replaceAll('{order}', Uri.encodeComponent(orderNumber));
  }

  Future<String?> _showPaymentProviderSheet(BranchPaymentInfo branch) {
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<String>(
      context: context,
      barrierLabel: AppLocalizations.of(context)!.cancel,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        Widget option({
          required String provider,
          required String title,
          required Color color,
        }) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(sheetContext).pop(provider),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        title[0],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: color),
                  ],
                ),
              ),
            ),
          );
        }

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.choosePayment,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.orderGoesToBranch(branch.name),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMain.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 18),
                if (branch.paymeUrl.isNotEmpty)
                  option(
                    provider: 'payme',
                    title: 'Payme',
                    color: const Color(0xFF00BAC8),
                  ),
                if (branch.clickUrl.isNotEmpty)
                  option(
                    provider: 'click',
                    title: 'Click',
                    color: const Color(0xFF0B6FDB),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddressPicker(
    BuildContext context,
    AppState state,
    AppLocalizations l10n,
  ) {
    var saving = false;
    String? error;
    showModalBottomSheet<void>(
      context: context,
      barrierLabel: AppLocalizations.of(context)!.cancel,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          Future<void> choose(String id) async {
            if (saving) return;
            setSheetState(() {
              saving = true;
              error = null;
            });
            final result = await state.setDefaultAddress(id);
            if (!sheetContext.mounted) return;
            if (result.ok) {
              Navigator.of(sheetContext).pop();
              return;
            }
            setSheetState(() {
              saving = false;
              error = result.error ?? l10n.addressUpdateFailed;
            });
          }

          return PopScope(
            canPop: !saving,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chooseAddress,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (saving) const LinearProgressIndicator(),
                    if (error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(sheetContext).colorScheme.error,
                          ),
                        ),
                      ),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: state.addresses
                              .map(
                                (address) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: saving
                                        ? null
                                        : () => choose(address.id),
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: address.isDefault
                                            ? AppColors.secondary
                                            : AppColors.bgMain,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  address.title,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(address.addressLine),
                                              ],
                                            ),
                                          ),
                                          if (address.isDefault)
                                            const Icon(
                                              Icons.check_rounded,
                                              color: AppColors.primaryDark,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: saving
                            ? null
                            : () {
                                Navigator.of(sheetContext).pop();
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.addresses);
                              },
                        child: Text(l10n.manageAddresses),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<_CardPaymentInput?> _showCardPaymentSheet(AppState state) async {
    final l10n = AppLocalizations.of(context)!;
    final cardController = TextEditingController();
    final expiryController = TextEditingController();
    String? errorText;

    return showModalBottomSheet<_CardPaymentInput>(
      context: context,
      barrierLabel: AppLocalizations.of(context)!.cancel,
      isScrollControlled: true,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  20,
                  24,
                  24 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.payByCard,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (state.cardPaymentText.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        state.cardPaymentText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMain.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: cardController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _CardNumberFormatter(),
                      ],
                      decoration: InputDecoration(hintText: l10n.cardNumber),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: expiryController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ExpiryDateFormatter(),
                      ],
                      decoration: InputDecoration(hintText: l10n.expiryDate),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          final digits = cardController.text.replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          final expiryDigits = expiryController.text.replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          final month = expiryDigits.length >= 2
                              ? int.tryParse(expiryDigits.substring(0, 2))
                              : null;
                          if (digits.length < 12 || digits.length > 19) {
                            setModalState(
                              () => errorText = l10n.invalidCardNumber,
                            );
                            return;
                          }
                          if (expiryDigits.length != 4 ||
                              month == null ||
                              month < 1 ||
                              month > 12) {
                            setModalState(
                              () => errorText = l10n.invalidExpiryDate,
                            );
                            return;
                          }
                          Navigator.of(sheetContext).pop(
                            _CardPaymentInput(
                              cardNumber: digits,
                              expireDate:
                                  '${expiryDigits.substring(2, 4)}${expiryDigits.substring(0, 2)}',
                            ),
                          );
                        },
                        child: Text(l10n.continueLabel),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<String?> _showOtpSheet(String otpSentPhone) async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    ModalRoute<dynamic>? route;
    final otpController = TextEditingController();
    final otpFocusNode = FocusNode();
    String? errorText;

    final result = await showModalBottomSheet<String>(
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
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  20,
                  24,
                  24 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.smsConfirmation,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.smsCodeSentTo(
                        otpSentPhone.isEmpty ? '***' : otpSentPhone,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMain.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SmsOtpDotsField(
                      controller: otpController,
                      focusNode: otpFocusNode,
                      onChanged: () => setModalState(() => errorText = null),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          final otp = otpController.text.replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          if (otp.length != 6) {
                            setModalState(
                              () => errorText = l10n.invalidSmsCode,
                            );
                            return;
                          }
                          Navigator.of(sheetContext).pop(otp);
                        },
                        child: Text(l10n.confirm),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    // A pop returns before the reverse transition has removed the field.
    otpFocusNode.unfocus();
    await route?.completed;
    otpFocusNode.dispose();
    otpController.dispose();
    return result;
  }
}

class _SmsOtpDotsField extends StatelessWidget {
  const _SmsOtpDotsField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => focusNode.requestFocus(),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              final filled = controller.text.length > index;
              return Container(
                width: 44,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.bgMain,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: filled ? AppColors.primary : AppColors.secondary,
                  ),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: filled ? 10 : 6,
                  height: filled ? 10 : 6,
                  decoration: BoxDecoration(
                    color: filled
                        ? AppColors.primaryDark
                        : AppColors.textMain.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
          Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMain.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              l10n.changeAddress,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardPaymentInput {
  const _CardPaymentInput({required this.cardNumber, required this.expireDate});

  final String cardNumber;
  final String expireDate;
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.selectedMethod,
    required this.availability,
    required this.onChanged,
  });

  final String selectedMethod;
  final PaymentMethodAvailability availability;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.paymentMethod,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Column(
            children: [
              if (availability.cashEnabled)
                _PaymentChoice(
                  selected: selectedMethod == 'cash',
                  title: l10n.payCash,
                  onTap: () => onChanged('cash'),
                ),
              if (availability.cashEnabled && availability.cardEnabled)
                const SizedBox(height: 10),
              if (availability.cardEnabled)
                _PaymentChoice(
                  selected: selectedMethod == 'card',
                  title: l10n.payByCard,
                  subtitle: availability.cardPaymentText.trim().isEmpty
                      ? null
                      : availability.cardPaymentText,
                  onTap: () => onChanged('card'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({
    required this.selected,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final bool selected;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary : AppColors.bgMain,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.secondary,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primaryDark : AppColors.textMain,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMain.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.disabled,
    required this.loading,
    required this.onTap,
  });

  final bool disabled;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final bottomInset = SafeAreaInsets.bottom(context);
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 16 + bottomInset),
      decoration: BoxDecoration(
        color: AppColors.bgWhite.withValues(alpha: 0.96),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SizedBox(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.orderTotal,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMain.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Money.uzs(context, state.cartTotalUzs),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 178,
              height: 56,
              child: ElevatedButton(
                onPressed: disabled ? null : onTap,
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : Text(l10n.checkout),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderMetaCard extends StatelessWidget {
  const _OrderMetaCard({
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.minOrder,
    required this.minOrderReached,
  });

  final int subtotal;
  final int deliveryFee;
  final int total;
  final int minOrder;
  final bool minOrderReached;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          _MetaRow(label: l10n.subtotal, value: Money.uzs(context, subtotal)),
          const SizedBox(height: 8),
          _MetaRow(
            label: l10n.deliveryFee,
            value: Money.uzs(context, deliveryFee),
          ),
          const SizedBox(height: 8),
          _MetaRow(label: l10n.orderTotal, value: Money.uzs(context, total)),
          if (minOrder > 0) ...[
            const SizedBox(height: 8),
            _MetaRow(label: l10n.minOrder, value: Money.uzs(context, minOrder)),
            if (!minOrderReached) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.minOrderNotReached,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMain.withValues(alpha: 0.7),
            ),
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({
    required this.line,
    required this.onAdd,
    required this.onRemove,
  });

  final CartLineView line;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    final description = line.description;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.bgMain,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: RemoteImage(
                url: product.primaryImageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMain.withValues(alpha: 0.6),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  Money.uzs(context, line.unitPriceUzs),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _Qty(qty: line.quantity, onAdd: onAdd, onRemove: onRemove),
        ],
      ),
    );
  }
}

class _Qty extends StatelessWidget {
  const _Qty({required this.qty, required this.onAdd, required this.onRemove});

  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QtyButton(icon: Icons.remove_rounded, onTap: onRemove),
        SizedBox(
          width: 28,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        _QtyButton(icon: Icons.add_rounded, onTap: onAdd),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Icon(
          icon,
          semanticLabel: icon == Icons.add_rounded
              ? AppLocalizations.of(context)!.increaseQty
              : AppLocalizations.of(context)!.decreaseQty,
          size: 18,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 19 ? digits.substring(0, 19) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(limited[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    final text = limited.length <= 2
        ? limited
        : '${limited.substring(0, 2)}/${limited.substring(2)}';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
