import 'package:flutter/material.dart';

import '../../models/banner_item.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/money.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/cart_quantity_control.dart';
import '../../widgets/remote_image.dart';
import '../../widgets/app_top_nav_bar.dart';
import '../../../l10n/app_localizations.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.category, this.collection});

  final Category? category;

  /// Подборка товаров (акция из баннера). Если задана — вместо категории.
  final ProductCollection? collection;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  var _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final collection = widget.collection;
    final category = collection == null
        ? (widget.category ?? state.categories.first)
        : null;
    final List<Product> products;
    if (collection != null) {
      final byId = {for (final p in state.products) p.id: p};
      products = [
        for (final id in collection.productIds)
          if (byId[id] != null) byId[id]!,
      ];
    } else {
      products = state.productsByCategory(category!.id);
    }

    // The catalog currently exposes is_popular only. Do not infer tags from titles.
    final shown = _filterIndex == 0
        ? products
        : products.where((p) => p.isPopular).toList();
    return AppScaffold(
      selectedTab: AppBottomTab.menu,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title:
                  collection?.title ??
                  state.categories
                      .firstWhere(
                        (current) => current.id == category!.id,
                        orElse: () => category!,
                      )
                      .title,
              filterIndex: _filterIndex,
              onFilterChange: (i) => setState(() => _filterIndex = i),
              onOpenFilters: () => _showFiltersSheet(context, l10n),
              l10n: l10n,
            ),
            Expanded(
              child: RefreshIndicator.adaptive(
                color: AppColors.primary,
                onRefresh: () => state.loadRemoteCatalog(forceRefresh: true),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 160),
                  itemCount: shown.isEmpty ? 1 : shown.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    if (shown.isEmpty) {
                      return Center(child: Text(l10n.nothingFound));
                    }
                    return _ProductRow(product: shown[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFiltersSheet(BuildContext context, AppLocalizations l10n) {
    final filters = <String>[l10n.filtersAll, l10n.filtersPopular];
    showModalBottomSheet<void>(
      context: context,
      barrierLabel: AppLocalizations.of(context)!.cancel,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            itemCount: filters.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final selected = index == _filterIndex;
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  setState(() => _filterIndex = index);
                  Navigator.of(sheetContext).pop();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.secondary : AppColors.bgMain,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          filters[index],
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.check_rounded,
                          color: AppColors.primaryDark,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.filterIndex,
    required this.onFilterChange,
    required this.onOpenFilters,
    required this.l10n,
  });

  final String title;
  final int filterIndex;
  final ValueChanged<int> onFilterChange;
  final VoidCallback onOpenFilters;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final filters = <String>[l10n.filtersAll, l10n.filtersPopular];
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
      child: Column(
        children: [
          AppTopNavBar(
            title: title,
            left: AppCircleNavButton(
              icon: Icons.chevron_left_rounded,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            right: AppCircleNavButton(
              icon: Icons.tune_rounded,
              label: l10n.openFilters,
              onTap: onOpenFilters,
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final selected = index == filterIndex;
                return ChoiceChip(
                  selected: selected,
                  label: Text(filters[index]),
                  onSelected: (_) => onFilterChange(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final qty = state.cartQuantityOf(product.id);
    final price = product.hasOptions
        ? product.displayPriceUzs
        : (qty > 0 ? product.priceUzs * qty : product.priceUzs);
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.product, arguments: product),
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Row(
          children: [
            Container(
              width: MediaQuery.sizeOf(context).width < 370 ? 80 : 112,
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: RemoteImage(
                  url: product.primaryImageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (product.badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE7E7),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            product.badge!,
                            style: const TextStyle(
                              color: Color(0xFFCC2E2E),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMain.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.rating > 0)
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  product.rating.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMain.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 2),
                          Text(
                            Money.catalog(
                              context,
                              price,
                              from: product.hasOptions,
                            ),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      Theme(
                        data: Theme.of(context),
                        child: CartQuantityControl(
                          product: product,
                          state: state,
                          compact: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
