import '../../l10n/app_localizations.dart';
import 'cart_selection.dart';

// Sales and the ledger use the same Asia/Tashkent calendar as the admin.
String tashkentDate(DateTime instant) {
  final date = instant.toUtc().add(const Duration(hours: 5));
  return '${date.day}.${date.month}.${date.year}';
}

class BonusTransaction {
  const BonusTransaction(
    this.id,
    this.externalId,
    this.amount,
    this.createdAt,
    this.type,
  );
  final int id;
  final String externalId;
  final int amount;
  final DateTime createdAt;
  String get dateLabel => tashkentDate(createdAt);
  final String type;
  factory BonusTransaction.fromJson(Map<String, dynamic> row) =>
      BonusTransaction(
        (row['id'] as num).toInt(),
        row['externalId']?.toString() ?? '',
        (row['amount'] as num).round(),
        DateTime.parse(row['createdAt']).toLocal(),
        row['type'] ?? '',
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'externalId': externalId,
    'amount': amount,
    'createdAt': createdAt.toIso8601String(),
    'type': type,
  };
}

class CustomerOrderItem {
  const CustomerOrderItem({
    required this.productId,
    this.titleUz = '',
    required this.title,
    required this.priceUzs,
    required this.quantity,
    this.selection = CartSelection.empty,
    this.requiresSelection = false,
  });

  final String productId;
  final String titleUz;
  final String title;
  final int priceUzs;
  final int quantity;
  final CartSelection selection;
  final bool requiresSelection;

  static CartSelection selectionFrom(Map<String, dynamic> item) {
    final opts = item['options'] as Map? ?? item;
    return CartSelection(
      portionId: (opts['portionId'] ?? opts['portion']?['id'])?.toString(),
      modifiers: {
        for (final option in opts['modifiers'] as List? ?? const [])
          if (option['id'] != null)
            option['id'].toString(): (option['quantity'] as num).toInt(),
      },
    );
  }

  int get totalUzs => priceUzs * quantity;
}

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.items,
    required this.addressTitle,
    required this.bonusEarned,
    this.totalAmountUzs,
    this.orderType = 'delivery',
    this.paymentStatus = '',
  });

  final String id;
  final DateTime createdAt;
  String get dateLabel => tashkentDate(createdAt);
  final String status;
  final List<CustomerOrderItem> items;
  final String addressTitle;
  final int bonusEarned;
  final int? totalAmountUzs;
  final String orderType;
  final String paymentStatus;
  bool get delivery => orderType == 'delivery';
  String location(AppLocalizations strings) {
    if (delivery) {
      // Only the server's field prefixes are localized, not the customer's text.
      final labels = {
        'Подъезд': strings.entrance,
        'Этаж': strings.floor,
        'Комментарий': strings.comment,
      };
      final comment = addressTitle.indexOf(', Комментарий: ');
      final end = comment == -1 ? addressTitle.length : comment;
      final address = addressTitle
          .substring(0, end)
          .replaceAllMapped(
            RegExp(r'(^|, )(Подъезд|Этаж): '),
            (m) => '${m[1]}${labels[m[2]]}: ',
          );
      return comment == -1
          ? address
          : '$address, ${strings.comment}: ${addressTitle.substring(end + ', Комментарий: '.length)}';
    }
    final name = addressTitle.replaceFirst(
      RegExp(r'^(Самовывоз|В ресторане|На месте|Olib ketish|Restoranda):\s*'),
      '',
    );
    return [
      orderType == 'pickup' ? strings.pickup : strings.atRestaurant,
      name,
    ].where((part) => part.isNotEmpty).join(': ');
  }

  int get totalUzs {
    if (totalAmountUzs != null && totalAmountUzs! > 0) {
      return totalAmountUzs!;
    }
    var total = 0;
    for (final item in items) {
      total += item.totalUzs;
    }
    return total;
  }
}
