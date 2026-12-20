import 'product.dart';

/// Выбранные покупателем размер и модификаторы одной позиции корзины.
///
/// Корзина хранит позиции по строковому ключу: для простого товара это его id
/// (совместимо со старыми сохранёнными корзинами), для товара с опциями —
/// `id|portionId|modId:qty,modId:qty`.
class CartSelection {
  const CartSelection({this.portionId, this.modifiers = const {}});

  final String? portionId;

  /// id опции модификатора → количество.
  final Map<String, int> modifiers;

  static const empty = CartSelection();

  bool get isEmpty => portionId == null && modifiers.isEmpty;

  /// Добавляет опции, которые выбираются автоматически (например, коробка
  /// под размер пиццы), и убирает ручной выбор в скрытых группах.
  /// Повторяет логику сервера.
  CartSelection withAutoOptions(Product product) {
    final result = Map<String, int>.of(modifiers);
    for (final group in product.modifierGroups) {
      if (!group.isHidden) continue;
      for (final option in group.options) {
        result.remove(option.id);
      }
    }
    for (var pass = 0; pass < 3; pass++) {
      final chosen = result.keys.toSet();
      var added = false;
      for (final group in product.modifierGroups) {
        for (final option in group.options) {
          if (result.containsKey(option.id)) continue;
          if (option.isTriggered(portionId, chosen)) {
            result[option.id] = 1;
            added = true;
          }
        }
      }
      if (!added) break;
    }
    return CartSelection(portionId: portionId, modifiers: result);
  }

  String keyFor(String productId) {
    if (isEmpty) return productId;
    final mods = modifiers.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final modsPart = mods.map((e) => '${e.key}:${e.value}').join(',');
    return '$productId|${portionId ?? ''}|$modsPart';
  }

  static String productIdOfKey(String key) => key.split('|').first;

  static CartSelection fromKey(String key) {
    final parts = key.split('|');
    if (parts.length < 3) return empty;
    final portionId = parts[1].isEmpty ? null : parts[1];
    final modifiers = <String, int>{};
    for (final entry in parts[2].split(',')) {
      if (entry.isEmpty) continue;
      final pair = entry.split(':');
      final qty = pair.length > 1 ? int.tryParse(pair[1]) ?? 0 : 1;
      if (qty > 0) modifiers[pair[0]] = qty;
    }
    return CartSelection(portionId: portionId, modifiers: modifiers);
  }

  /// Цена одной единицы с учётом размера и модификаторов.
  /// Должна совпадать с расчётом на сервере (бесплатные — самые дешёвые единицы группы).
  int unitPrice(Product product) {
    var price = product.priceUzs;
    if (portionId != null) {
      for (final portion in product.portions) {
        if (portion.id == portionId) price = portion.priceUzs;
      }
    }
    for (final group in product.modifierGroups) {
      final units = <int>[];
      for (final option in group.options) {
        final qty = modifiers[option.id] ?? 0;
        for (var i = 0; i < qty; i++) {
          units.add(option.priceFor(portionId));
        }
      }
      units.sort();
      final free = group.freeQty.clamp(0, units.length);
      for (final value in units.skip(free)) {
        price += value;
      }
    }
    return price;
  }

  /// Подпись для корзины: «30 см, Пышное, Сыр ×2».
  String describe(Product product) {
    final parts = <String>[];
    if (portionId != null) {
      for (final portion in product.portions) {
        if (portion.id == portionId) parts.add(portion.title);
      }
    }
    for (final group in product.modifierGroups) {
      for (final option in group.options) {
        final qty = modifiers[option.id] ?? 0;
        if (qty <= 0) continue;
        parts.add(qty > 1 ? '${option.title} ×$qty' : option.title);
      }
    }
    return parts.join(', ');
  }

  /// Все выбранные опции всё ещё существуют у товара (каталог мог обновиться).
  bool isValidFor(Product product) {
    if (portionId != null &&
        !product.portions.any((portion) => portion.id == portionId)) {
      return false;
    }
    final known = {
      for (final group in product.modifierGroups)
        for (final option in group.options) option.id,
    };
    return modifiers.keys.every(known.contains);
  }
}

/// Позиция корзины, готовая для отображения.
class CartLineView {
  const CartLineView({
    required this.key,
    required this.product,
    required this.selection,
    required this.quantity,
  });

  final String key;
  final Product product;
  final CartSelection selection;
  final int quantity;

  int get unitPriceUzs => selection.unitPrice(product);
  int get totalUzs => unitPriceUzs * quantity;
  String get description => selection.describe(product);
}
