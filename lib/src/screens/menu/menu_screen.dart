import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/layout.dart';
import '../../utils/money.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/catalog_retry.dart';
import '../../widgets/remote_image.dart';
import '../../../l10n/app_localizations.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _query = '';
  final _search = TextEditingController();
  bool _refreshingList = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _subtitle(Category category, AppLocalizations l10n) =>
      category.productCount == 0
      ? ''
      : l10n.categoryProductCount(category.productCount);

  List<Category> _matchingCategories(BuildContext context, String query) {
    final categories = AppStateScope.of(context).categories;
    if (query.isEmpty) return categories;
    final l10n = AppLocalizations.of(context)!;
    return categories.where((category) {
      final text = '${category.title} ${_subtitle(category, l10n)}';
      return text.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final query = _query.trim().toLowerCase();
    final matches = state.products.where((product) => product.matches(query));
    final categories = _matchingCategories(context, query);
    final horizontalPadding = AppLayout.horizontalPadding(context);
    final spacing = AppLayout.gridSpacing(context);
    final width = MediaQuery.sizeOf(context).width - (horizontalPadding * 2);
    final itemWidth = (width - spacing) / 2;
    final aspectRatio = itemWidth / (AppLayout.isCompact(context) ? 194 : 206);
    return AppScaffold(
      selectedTab: AppBottomTab.menu,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                18,
                horizontalPadding,
                12,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.menu,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: _refreshingList ? null : _showCategoriesSheet,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.30),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.20),
                            ),
                          ),
                          child: _refreshingList
                              ? const Center(
                                  child: SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.format_list_bulleted_rounded,
                                  semanticLabel: l10n.showCategories,
                                  color: AppColors.primaryDark,
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _search,
                    onTap: () => state.loadRemoteCatalog(forceRefresh: true),
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: l10n.searchDishPlaceholder,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.clearSearch,
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear_rounded),
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator.adaptive(
                color: AppColors.primary,
                onRefresh: () => state.loadRemoteCatalog(forceRefresh: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    6,
                    horizontalPadding,
                    160,
                  ),
                  children: [
                    if (state.initialCatalogFailed)
                      const CatalogRetry()
                    else if (query.isNotEmpty &&
                        matches.isEmpty &&
                        categories.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l10n.nothingFound)),
                      ),
                    if (query.isNotEmpty)
                      for (final product in matches)
                        ListTile(
                          title: Text(product.title),
                          subtitle: Text(
                            Money.catalog(
                              context,
                              product.displayPriceUzs,
                              from: product.hasOptions,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.product, arguments: product),
                        ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categories.length > 1
                          ? categories.length - 1
                          : categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: aspectRatio,
                      ),
                      itemBuilder: (context, index) {
                        final c = categories[index];
                        return _CategoryCard(
                          title: c.title,
                          subtitle: _subtitle(c, l10n),
                          imageUrl: c.imageUrl,
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.category, arguments: c),
                        );
                      },
                    ),
                    if (categories.length > 1) ...[
                      const SizedBox(height: 14),
                      _WideCategoryCard(
                        title: categories.last.title,
                        subtitle: _subtitle(categories.last, l10n),
                        imageUrl: categories.last.imageUrl,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.category,
                          arguments: categories.last,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCategoriesSheet() async {
    if (_refreshingList) return;
    setState(() => _refreshingList = true);
    final ok = await AppStateScope.of(
      context,
    ).loadRemoteCatalog(forceRefresh: true);
    if (!mounted) return;
    setState(() => _refreshingList = false);
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final l10n = AppLocalizations.of(context)!;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.catalogRefreshFailed)));
      return;
    }
    final query = _query.trim().toLowerCase();
    showModalBottomSheet<void>(
      context: context,
      barrierLabel: l10n.cancel,
      backgroundColor: AppColors.bgWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final categories = _matchingCategories(sheetContext, query);
        if (categories.isEmpty) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(AppLocalizations.of(sheetContext)!.nothingFound),
            ),
          );
        }
        return SafeArea(
          top: false,
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.category, arguments: category);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgMain,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    category.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 116,
                  height: 104,
                  child: RemoteImage(url: imageUrl, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textMain.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WideCategoryCard extends StatelessWidget {
  const _WideCategoryCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [AppColors.bgWhite, Color(0xFFF5F0EA)],
          ),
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMain.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.goTo,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 6),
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
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: 126,
                height: 104,
                child: RemoteImage(url: imageUrl, fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
