import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/money.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/order_status_view.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    // Пока есть незавершённые заказы — обновляем статусы каждые 20 секунд.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      final state = AppStateScope.of(context);
      if (state.orders.any((o) => OrderStatusInfo.isActive(o.status))) {
        _refresh();
      }
    });
  }

  void _refresh() {
    if (!mounted) return;
    AppStateScope.of(context).refreshCustomerAccount();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final orders = state.orders;

    return AppScaffold(
      selectedTab: AppBottomTab.orders,
      appBar: AppBar(title: Text(l10n.orders)),
      body: RefreshIndicator.adaptive(
        color: AppColors.primary,
        onRefresh: () async {
          await state.refreshCustomerAccount();
        },
        child: orders.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.55,
                    child: Center(
                      child: Text(
                        l10n.noOrdersYet,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 160),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.orderDetails, arguments: order),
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
                                  order.id,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              OrderStatusChip(status: order.status),
                            ],
                          ),
                          if (OrderStatusInfo.isActive(order.status)) ...[
                            const SizedBox(height: 14),
                            OrderStatusTracker(
                              status: order.status,
                              compact: true,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            '${order.createdAt.day}.${order.createdAt.month}.${order.createdAt.year} • ${order.addressTitle}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMain.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.orderItems,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          ...order.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.title} x${item.quantity}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    Money.uzs(context, item.totalUzs),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  Money.uzs(context, order.totalUzs),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.accent,
                                      ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  state.repeatOrder(order, state.products);
                                  Navigator.of(
                                    context,
                                  ).pushNamed(AppRoutes.cart);
                                },
                                child: Text(l10n.repeatOrder),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
