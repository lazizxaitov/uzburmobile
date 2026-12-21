import 'package:flutter/material.dart';

import '../../models/cart_selection.dart';
import '../../models/product.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/layout.dart';
import '../../utils/money.dart';
import '../../utils/safe_area.dart';
import '../../widgets/app_backdrop.dart';
import '../../widgets/app_top_nav_bar.dart';
import '../../widgets/remote_image.dart';
import '../../../l10n/app_localizations.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  late final PageController _pageController;
  var _page = 0;
  String? _portionId;
  final Map<String, int> _modifiers = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    final p = widget.product;
    if (p.portions.isNotEmpty) {
      // По умолчанию — размер с базовой ценой товара (так его отдаёт iiko).
      _portionId = p.portions
          .firstWhere(
            (portion) => portion.priceUzs == p.priceUzs,
            orElse: () => p.portions.first,
          )
          .id;
    }
    for (final group in p.modifierGroups) {
      if (group.isHidden) continue;
      // Обязательный выбор одного варианта без значения по умолчанию —
      // сразу выбираем самый дорогой (та же цена, что в списке товаров).
      final hasDefault = group.options.any((option) => option.defaultQty > 0);
      if (group.isRequired && group.isSingleChoice && !hasDefault) {
        final top = group.options.reduce(
          (a, b) => b.priceUzs > a.priceUzs ? b : a,
        );
        _modifiers[top.id] = 1;
        continue;
      }
      var left = group.maxQty;
      for (final option in group.options) {
        final qty = option.defaultQty.clamp(0, option.maxQty).clamp(0, left);
        if (qty > 0) {
          _modifiers[option.id] = qty;
          left -= qty;
        }
      }
    }
  }

  /// Выбор покупателя + автоматически добавленные опции (коробки и т.п.).
  CartSelection get _selection => CartSelection(
    portionId: _portionId,
    modifiers: Map.of(_modifiers),
  ).withAutoOptions(widget.product);

  int _groupQty(ModifierGroup group) {
    final mods = _selection.modifiers;
    var total = 0;
    for (final option in group.options) {
      total += mods[option.id] ?? 0;
    }
    return total;
  }

  void _setQty(ModifierGroup group, ModifierOption option, int qty) {
    setState(() {
      if (group.isSingleChoice) {
        for (final other in group.options) {
          _modifiers.remove(other.id);
        }
      }
      if (qty > 0) {
        _modifiers[option.id] = qty;
      } else {
        _modifiers.remove(option.id);
      }
    });
  }

  void _addToCart(AppState state) {
    final p = widget.product;
    for (final group in p.modifierGroups) {
      if (group.isHidden) continue;
      if (_groupQty(group) < group.minQty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_tr(context, 'Выберите', 'Tanlang')}: ${group.title}',
            ),
          ),
        );
        return;
      }
    }
    state.addToCart(p, selection: _selection);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            _tr(context, 'Добавлено в корзину', "Savatga qo'shildi"),
          ),
        ),
      );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final p = widget.product;
    if (!state.hasProduct(p.id)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            _tr(
              context,
              'Товар сейчас недоступен',
              'Mahsulot hozir mavjud emas',
            ),
          ),
        ),
      );
    }
    final images = p.imageUrls.isEmpty ? const <String>[] : p.imageUrls;
    final horizontalPadding = AppLayout.horizontalPadding(context);
    final compact = AppLayout.isCompact(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: AppBackdrop(
        topGlowAlignment: Alignment.topRight,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        MediaQuery.paddingOf(context).top +
                        AppTopNavBar.height +
                        10,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      10,
                    ),
                    child: Container(
                      height: compact ? 272 : 300,
                      decoration: BoxDecoration(
                        color: AppColors.bgWhite.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.55),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 18,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          if (images.isEmpty)
                            const Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 44,
                              ),
                            )
                          else
                            PageView.builder(
                              controller: _pageController,
                              itemCount: images.length,
                              onPageChanged: (i) => setState(() => _page = i),
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.all(22),
                                  child: RemoteImage(
                                    url: images[index],
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                  ),
                                );
                              },
                            ),
                          if (p.rating > 0)
                            Positioned(
                              top: 16,
                              left: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgMain.withValues(
                                    alpha: 0.85,
                                  ),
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
                                    const SizedBox(width: 3),
                                    Text(
                                      p.rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (images.length > 1)
                            Positioned(
                              bottom: 14,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: _Dots(
                                  count: images.length,
                                  activeIndex: _page,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      6,
                      horizontalPadding,
                      120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (p.portions.length > 1) ...[
                          _SectionTitle(
                            title: _tr(context, 'Размер', "O'lcham"),
                            hint: _tr(context, 'Обязательно', 'Majburiy'),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: p.portions
                                .map(
                                  (portion) => _ChoiceChip(
                                    label: portion.title,
                                    sublabel: Money.uzs(
                                      context,
                                      portion.priceUzs,
                                    ),
                                    selected: portion.id == _portionId,
                                    onTap: () =>
                                        setState(() => _portionId = portion.id),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 18),
                        ],
                        for (final group in p.modifierGroups.where(
                          (group) => !group.isHidden,
                        )) ...[
                          _SectionTitle(
                            title: group.title,
                            hint: _groupHint(context, group),
                            error: _groupQty(group) < group.minQty,
                          ),
                          const SizedBox(height: 8),
                          ...group.options.map(
                            (option) => _ModifierTile(
                              option: option,
                              group: group,
                              qty: _modifiers[option.id] ?? 0,
                              priceUzs: option.priceFor(_portionId),
                              groupFull: _groupQty(group) >= group.maxQty,
                              onChanged: (qty) => _setQty(group, option, qty),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        if (p.badge != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE7E7),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              p.badge!,
                              style: const TextStyle(
                                color: Color(0xFFCC2E2E),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          l10n.description,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.description,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMain.withValues(
                                  alpha: 0.7,
                                ),
                                height: 1.5,
                              ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.ingredients,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: p.ingredients
                              .map((ingredient) => _Chip(label: ingredient))
                              .toList(),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.recommendations,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 12),
                        _Recommendations(
                          onTap: () => Navigator.of(
                            context,
                          ).pushReplacementNamed(AppRoutes.menu),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: AppTopNavBar(
                title: p.title,
                left: AppCircleNavButton(
                  icon: Icons.chevron_left_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                right: AppCircleNavButton(
                  icon: state.isFavorite(p.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: state.isFavorite(p.id)
                      ? AppColors.accent
                      : AppColors.textMain,
                  onTap: () => state.toggleFavorite(p.id),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomBuyBar(
                priceUzs: _selection.unitPrice(p),
                onAdd: () => _addToCart(state),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBuyBar extends StatelessWidget {
  const _BottomBuyBar({required this.priceUzs, required this.onAdd});

  final int priceUzs;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = SafeAreaInsets.bottom(context);
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 14 + bottomInset),
      decoration: BoxDecoration(
        color: AppColors.bgWhite.withValues(alpha: 0.96),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, -6),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.price,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMain.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Money.uzs(context, priceUzs),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 10,
                shadowColor: AppColors.primary.withValues(alpha: 0.22),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              onPressed: onAdd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_shopping_cart_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    l10n.toCart,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 18 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary
                : AppColors.textMain.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textMain.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}

class _Recommendations extends StatelessWidget {
  const _Recommendations({required this.onTap});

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
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Icon(
                  Icons.local_drink_rounded,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.addDrink,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.makeOrderTastier,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMain.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

String _tr(BuildContext context, String ru, String uz) =>
    Localizations.localeOf(context).languageCode == 'uz' ? uz : ru;

String _groupHint(BuildContext context, ModifierGroup group) {
  if (group.isRequired) {
    if (group.minQty == group.maxQty) {
      return group.minQty == 1
          ? _tr(context, 'Обязательно', 'Majburiy')
          : _tr(
              context,
              'Выберите ${group.minQty}',
              '${group.minQty} ta tanlang',
            );
    }
    return _tr(
      context,
      'Выберите от ${group.minQty} до ${group.maxQty}',
      '${group.minQty} dan ${group.maxQty} gacha tanlang',
    );
  }
  if (group.maxQty == 1) return _tr(context, 'По желанию', 'Ixtiyoriy');
  return _tr(context, 'До ${group.maxQty}', '${group.maxQty} tagacha');
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.hint,
    this.error = false,
  });

  final String title;
  final String hint;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          hint,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: error
                ? AppColors.accent
                : AppColors.textMain.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.sublabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.bgWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.secondary.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textMain,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sublabel,
              style: TextStyle(
                fontSize: 12,
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : AppColors.textMain.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModifierTile extends StatelessWidget {
  const _ModifierTile({
    required this.option,
    required this.group,
    required this.qty,
    required this.groupFull,
    required this.onChanged,
    required this.priceUzs,
  });

  final int priceUzs;
  final ModifierOption option;
  final ModifierGroup group;
  final int qty;
  final bool groupFull;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = qty > 0;
    final stepper = !group.isSingleChoice && option.maxQty > 1;
    final canAdd = qty < option.maxQty && (!groupFull || group.isSingleChoice);

    void toggle() {
      if (group.isSingleChoice) {
        // В обязательной группе с одним выбором снять выбор нельзя — только сменить.
        if (selected && !group.isRequired) {
          onChanged(0);
        } else {
          onChanged(1);
        }
        return;
      }
      if (selected) {
        onChanged(0);
      } else if (canAdd) {
        onChanged(1);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: stepper ? (canAdd ? () => onChanged(qty + 1) : null) : toggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.bgWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.secondary.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              if (!stepper)
                Icon(
                  group.isSingleChoice
                      ? (selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded)
                      : (selected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded),
                  color: selected
                      ? AppColors.primary
                      : AppColors.textMain.withValues(alpha: 0.35),
                  size: 22,
                ),
              if (!stepper) const SizedBox(width: 10),
              Expanded(
                child: Text(
                  option.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (priceUzs > 0)
                Text(
                  '+${Money.uzs(context, priceUzs)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain.withValues(alpha: 0.7),
                  ),
                ),
              if (stepper) ...[
                const SizedBox(width: 8),
                _StepButton(
                  icon: Icons.remove_rounded,
                  onTap: qty > 0 ? () => onChanged(qty - 1) : null,
                ),
                SizedBox(
                  width: 26,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                _StepButton(
                  icon: Icons.add_rounded,
                  onTap: canAdd ? () => onChanged(qty + 1) : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(
            alpha: onTap == null ? 0.25 : 0.6,
          ),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Icon(
          icon,
          size: 16,
          color: AppColors.primaryDark.withValues(
            alpha: onTap == null ? 0.4 : 1,
          ),
        ),
      ),
    );
  }
}
