import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../models/customer_order.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/money.dart';
import '../../widgets/order_status_view.dart';
import 'repeat_order_button.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Берём актуальную версию заказа из состояния — статус обновляется в фоне.
    final state = AppStateScope.of(context);
    final order = state.orders.firstWhere(
      (item) => item.id == this.order.id,
      orElse: () => this.order,
    );

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text(l10n.orderDetails)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          _HeroSection(
            orderNumber: order.id,
            delivery: order.delivery,
            status: order.status,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OrderStatusTracker(
                  delivery: order.delivery,
                  status: order.status,
                ),
                const SizedBox(height: 18),
                _InfoTile(
                  icon: Icons.calendar_today_rounded,
                  label: l10n.orderDate,
                  value: order.dateLabel,
                ),
                const SizedBox(height: 12),
                _InfoTile(
                  icon: Icons.location_on_outlined,
                  label: order.delivery
                      ? l10n.deliveryAddresses
                      : (Localizations.localeOf(context).languageCode == 'uz'
                            ? 'Filial'
                            : 'Филиал'),
                  value: order.location(
                    Localizations.localeOf(context).languageCode == 'uz',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.orderItems,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _Section(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.quantity} x ${Money.uzs(context, item.priceUzs)}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.textMain.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Money.uzs(context, item.totalUzs),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _Section(
            child: Column(
              children: [
                if (state.earnedFor(order.id) > 0) ...[
                  _MetaRow(
                    label: l10n.bonuses,
                    value: '+${state.earnedFor(order.id)}',
                  ),
                  const SizedBox(height: 10),
                ],
                _MetaRow(
                  label: l10n.total,
                  value: Money.uzs(context, order.totalUzs),
                  emphasize: true,
                ),
                RepeatOrderButton(order),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.delivery,
    required this.orderNumber,
    required this.status,
    required this.child,
  });

  final bool delivery;
  final String orderNumber;
  final String status;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  orderNumber,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OrderStatusChip(delivery: delivery, status: status),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 19, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMain.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '—' : value,
                  softWrap: true,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: child,
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final titleStyle = emphasize
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.accent,
          )
        : Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMain.withValues(alpha: 0.65),
            ),
          ),
        ),
        Text(value, style: titleStyle),
      ],
    );
  }
}
