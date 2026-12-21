class Product {
  const Product({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.priceUzs,
    required this.rating,
    required this.imageUrls,
    this.ingredients = const <String>[],
    this.badge,
    this.stock,
    this.searchText = '',
    this.portions = const <ProductPortion>[],
    this.modifierGroups = const <ModifierGroup>[],
  });

  final String id;
  final String categoryId;
  final String title;
  final String description;
  final int priceUzs;
  final double rating;
  final List<String> imageUrls;
  final List<String> ingredients;
  final String? badge;
  final int? stock;
  final String searchText;

  bool matches(String query) {
    String normalize(String value) => value
        .toLowerCase()
        .replaceAll(RegExp("[‘’'`ʻʼ]"), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final text = normalize(
      [id, title, description, ...ingredients, searchText].join(' '),
    );
    return normalize(query).split(' ').every(text.contains);
  }

  /// Размеры (порции). Если пусто — у товара одна цена [priceUzs].
  final List<ProductPortion> portions;

  /// Группы модификаторов (тесто, соус, добавки и т.п.).
  final List<ModifierGroup> modifierGroups;

  String get primaryImageUrl => imageUrls.isEmpty ? '' : imageUrls.first;

  /// Перед добавлением в корзину нужно открыть экран выбора.
  bool get hasOptions => portions.length > 1 || modifierGroups.isNotEmpty;

  /// Цена для списков: базовая (или минимальный размер) + самый дорогой вариант
  /// в каждой обязательной группе. Нужна, когда цену товара задаёт модификатор
  /// (базовая цена в iiko — 0).
  int get displayPriceUzs {
    var price = minPriceUzs;
    for (final group in modifierGroups) {
      if (group.isHidden || !group.isRequired || group.options.isEmpty) {
        continue;
      }
      final maxOption = group.options
          .map((option) => option.priceUzs)
          .reduce((a, b) => a > b ? a : b);
      price += maxOption * group.minQty;
    }
    return price;
  }

  /// Минимальная цена товара (для подписи «от …»).
  int get minPriceUzs {
    if (portions.isEmpty) return priceUzs;
    return portions.map((p) => p.priceUzs).reduce((a, b) => a < b ? a : b);
  }
}

class ProductPortion {
  const ProductPortion({
    required this.id,
    required this.title,
    required this.priceUzs,
  });

  final String id;
  final String title;
  final int priceUzs;
}

class ModifierGroup {
  const ModifierGroup({
    required this.id,
    required this.title,
    required this.minQty,
    required this.maxQty,
    required this.freeQty,
    required this.options,
    this.isHidden = false,
  });

  final String id;
  final String title;

  /// Скрытая группа (например, коробки): покупатель её не видит,
  /// опции добавляются только автоматически.
  final bool isHidden;
  final int minQty;
  final int maxQty;
  final int freeQty;
  final List<ModifierOption> options;

  bool get isRequired => minQty > 0;

  /// Выбор ровно одного варианта — показываем как переключатель.
  bool get isSingleChoice => maxQty == 1;
}

class ModifierOption {
  const ModifierOption({
    required this.id,
    required this.title,
    required this.priceUzs,
    required this.maxQty,
    required this.defaultQty,
    this.portionPrices = const <String, int>{},
    this.autoTriggers = const <String>[],
  });

  /// Когда опция добавляется сама: `always`, `o:ID опции`, `p:ID размера`.
  final List<String> autoTriggers;

  bool isTriggered(String? portionId, Set<String> selectedIds) =>
      autoTriggers.any((trigger) {
        if (trigger == 'always') return true;
        if (trigger.length < 3) return false;
        final id = trigger.substring(2);
        return trigger.startsWith('p:')
            ? portionId == id
            : selectedIds.contains(id);
      });

  final String id;
  final String title;
  final int priceUzs;
  final int maxQty;
  final int defaultQty;

  /// Цена для конкретного размера товара: id порции → цена (из iiko).
  final Map<String, int> portionPrices;

  int priceFor(String? portionId) =>
      (portionId != null ? portionPrices[portionId] : null) ?? priceUzs;
}
