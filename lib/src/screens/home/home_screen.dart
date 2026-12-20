import 'package:flutter/material.dart';

import '../../models/banner_item.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/layout.dart';
import '../../utils/money.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/cart_quantity_control.dart';
import '../../widgets/remote_image.dart';
import '../../../l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final horizontalPadding = AppLayout.horizontalPadding(context);
    final normalizedQuery = _query.trim().toLowerCase();
    final filteredProducts = normalizedQuery.isEmpty
        ? state.products
        : state.products.where((product) {
            final text =
                '${product.title} ${product.description} ${product.ingredients.join(' ')}'
                    .toLowerCase();
            return text.contains(normalizedQuery);
          }).toList();
    final filteredCategories = normalizedQuery.isEmpty
        ? state.categories
        : state.categories
              .where(
                (category) =>
                    category.title.toLowerCase().contains(normalizedQuery),
              )
              .toList();
    Category? selectedCategory;
    final selectedId = _selectedCategoryId;
    if (selectedId != null && selectedId.isNotEmpty) {
      for (final category in filteredCategories) {
        if (category.id == selectedId) {
          selectedCategory = category;
          break;
        }
      }
    }
    selectedCategory ??= filteredCategories.isNotEmpty
        ? filteredCategories.first
        : null;
    final selectedCategoryProducts = selectedCategory == null
        ? <Product>[]
        : filteredProducts
              .where((product) => product.categoryId == selectedCategory!.id)
              .take(5)
              .toList();
    return AppScaffold(
      selectedTab: AppBottomTab.home,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              l10n: l10n,
              title: state.cafeName,
              horizontalPadding: horizontalPadding,
              onSearchChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: RefreshIndicator.adaptive(
                color: AppColors.primary,
                onRefresh: () => state.loadRemoteCatalog(
                  localeCode: Localizations.localeOf(context).languageCode,
                  forceRefresh: true,
                ),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.only(bottom: 140),
                  children: [
                    const SizedBox(height: 8),
                    _Banner(state: state, horizontalPadding: horizontalPadding),
                    const SizedBox(height: 18),
                    _CategoriesRow(
                      categories: filteredCategories,
                      horizontalPadding: horizontalPadding,
                      selectedCategoryId: selectedCategory?.id,
                      onSelected: (category) =>
                          setState(() => _selectedCategoryId = category.id),
                    ),
                    if (selectedCategory != null) ...[
                      const SizedBox(height: 18),
                      _CategoryProductsSection(
                        category: selectedCategory,
                        products: selectedCategoryProducts,
                        horizontalPadding: horizontalPadding,
                      ),
                    ],
                    const SizedBox(height: 10),
                    _PopularGrid(
                      products: filteredProducts,
                      horizontalPadding: horizontalPadding,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.l10n,
    required this.title,
    required this.horizontalPadding,
    required this.onSearchChanged,
  });

  final AppLocalizations l10n;
  final String title;
  final double horizontalPadding;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 18, horizontalPadding, 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.welcomeTo,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMain.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: AppLayout.isCompact(context) ? 24 : 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (state.authorized)
                _BonusPill(
                  balance: state.bonusBalance,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.bonuses),
                )
              else
                _LoginPill(
                  label: l10n.login,
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.login),
                ),
              const SizedBox(width: 8),
              Stack(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.profile),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.30),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.20),
                        ),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.bgMain, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: l10n.searchMenuPlaceholder,
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.state, required this.horizontalPadding});

  final AppState state;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final banners = state.banners.isNotEmpty ? state.banners : [null];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: SizedBox(
        height: AppLayout.isCompact(context) ? 174 : 184,
        child: PageView.builder(
          controller: PageController(viewportFraction: 1),
          itemCount: banners.length,
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.only(
              right: index == banners.length - 1 ? 0 : 0,
            ),
            child: _BannerCard(state: state, banner: banners[index]),
          ),
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.state, required this.banner});

  final AppState state;
  final dynamic banner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = AppLayout.isCompact(context);
    final bannerImage = _resolveBannerImage();
    final bannerTitle = banner?.title ?? 'Семейный\nкомбо';
    final isPlainImageBanner = banner != null && banner.bannerType == 'image';

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => _openBannerTarget(context, banner),
      child: Container(
        height: compact ? 174 : 184,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: isPlainImageBanner
              ? null
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB88E5C), Color(0xFFE8D8C3)],
                ),
          color: isPlainImageBanner ? AppColors.bgWhite : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: isPlainImageBanner
            ? SizedBox.expand(
                child: RemoteImage(url: bannerImage, fit: BoxFit.cover),
              )
            : Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        compact ? 16 : 18,
                        18,
                        18,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgWhite.withValues(
                                      alpha: 0.8,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    l10n.promo,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.accent,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  bannerTitle,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        fontSize: compact ? 20 : 22,
                                        height: 1.1,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDeep,
                                      ),
                                ),
                                const Spacer(),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.order,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: SizedBox(
                              width: compact ? 132 : 148,
                              height: double.infinity,
                              child: Container(
                                color: AppColors.bgWhite.withValues(
                                  alpha: 0.22,
                                ),
                                child: RemoteImage(
                                  url: bannerImage,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  String _resolveBannerImage() {
    if (banner != null && banner.useTargetImage) {
      if (banner.bannerType == 'product' && banner.targetProductId != null) {
        for (final product in state.products) {
          if (product.id == banner.targetProductId &&
              product.primaryImageUrl.isNotEmpty) {
            return product.primaryImageUrl;
          }
        }
      }
      if (banner.bannerType == 'products') {
        for (final id in banner.targetProductIds) {
          for (final product in state.products) {
            if (product.id == id && product.primaryImageUrl.isNotEmpty) {
              return product.primaryImageUrl;
            }
          }
        }
      }
      if (banner.bannerType == 'category' && banner.targetCategoryId != null) {
        for (final category in state.categories) {
          if (category.id == banner.targetCategoryId &&
              category.imageUrl.isNotEmpty) {
            return category.imageUrl;
          }
        }
      }
    }
    if (banner?.imageUrl != null && (banner!.imageUrl).isNotEmpty) {
      return banner!.imageUrl;
    }
    return state.categories.length > 1 ? state.categories[1].imageUrl : '';
  }

  void _openBannerTarget(BuildContext context, dynamic banner) {
    if (banner == null) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.menu);
      return;
    }
    final state = AppStateScope.of(context);
    if (banner.bannerType == 'product' && banner.targetProductId != null) {
      for (final product in state.products) {
        if (product.id == banner.targetProductId) {
          Navigator.of(
            context,
          ).pushNamed(AppRoutes.product, arguments: product);
          return;
        }
      }
    }
    if (banner.bannerType == 'products' &&
        (banner.targetProductIds as List<String>).isNotEmpty) {
      Navigator.of(context).pushNamed(
        AppRoutes.category,
        arguments: ProductCollection(
          title: banner.title as String,
          productIds: banner.targetProductIds as List<String>,
        ),
      );
      return;
    }
    if (banner.bannerType == 'category' && banner.targetCategoryId != null) {
      for (final category in state.categories) {
        if (category.id == banner.targetCategoryId) {
          Navigator.of(
            context,
          ).pushNamed(AppRoutes.category, arguments: category);
          return;
        }
      }
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.menu);
  }
}

class _CategoriesRow extends StatelessWidget {
  const _CategoriesRow({
    required this.categories,
    required this.horizontalPadding,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<Category> categories;
  final double horizontalPadding;
  final String? selectedCategoryId;
  final ValueChanged<Category> onSelected;

  @override
  Widget build(BuildContext context) {
    final categories = this.categories;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final c = categories[index];
          final selected = c.id == selectedCategoryId;
          return ChoiceChip(
            label: Text(c.title),
            selected: selected,
            onSelected: (_) => onSelected(c),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemCount: categories.length,
      ),
    );
  }
}

class _CategoryProductsSection extends StatelessWidget {
  const _CategoryProductsSection({
    required this.category,
    required this.products,
    required this.horizontalPadding,
  });

  final Category category;
  final List<Product> products;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  category.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.category, arguments: category),
                child: Text(l10n.goTo),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final product = products[index];
                return SizedBox(
                  width: 164,
                  child: _HorizontalProductTile(product: product),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalProductTile extends StatelessWidget {
  const _HorizontalProductTile({required this.product});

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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6)),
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
            Expanded(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox.expand(
                    child: RemoteImage(
                      url: product.primaryImageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    Money.uzs(context, price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CartQuantityControl(
                  product: product,
                  state: state,
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularGrid extends StatelessWidget {
  const _PopularGrid({required this.products, required this.horizontalPadding});

  final List<Product> products;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final products = this.products.take(4).toList();
    final spacing = AppLayout.gridSpacing(context);
    final width = MediaQuery.sizeOf(context).width - (horizontalPadding * 2);
    final itemWidth = (width - spacing) / 2;
    final aspectRatio = itemWidth / (AppLayout.isCompact(context) ? 220 : 232);
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 12, horizontalPadding, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.popular,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: aspectRatio,
            ),
            itemBuilder: (context, index) {
              final p = products[index];
              return _ProductTile(product: p);
            },
          ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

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
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 16,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (product.rating > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgMain.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Expanded(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox.expand(
                      child: RemoteImage(
                        url: product.primaryImageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      Money.uzs(context, price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CartQuantityControl(
                    product: product,
                    state: state,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Баланс бонусов в шапке: золотая монета + сумма.
class _BonusPill extends StatelessWidget {
  const _BonusPill({required this.balance, required this.onTap});

  final int balance;
  final VoidCallback onTap;

  String _format(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFFF4DA),
              AppColors.secondary.withValues(alpha: 0.45),
            ],
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: const Color(0xFFE9C46A).withValues(alpha: 0.55),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1FC9962B),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Coin(size: 30),
            const SizedBox(width: 8),
            Text(
              _format(balance),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textMain,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Монета: золотой градиент, ободок и блик.
class _Coin extends StatelessWidget {
  const _Coin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE08A), Color(0xFFF2B53A), Color(0xFFC98A12)],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40B07A10),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.12),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFFFF1C2).withValues(alpha: 0.9),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.star_rounded,
          size: size * 0.5,
          color: const Color(0xFFFFF6D6),
        ),
      ),
    );
  }
}

/// Кнопка «Войти» для неавторизованного пользователя.
class _LoginPill extends StatelessWidget {
  const _LoginPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.login_rounded, size: 18, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
