class CustomerOrderItem {
  const CustomerOrderItem({
    required this.productId,
    required this.title,
    required this.priceUzs,
    required this.quantity,
  });

  final String productId;
  final String title;
  final int priceUzs;
  final int quantity;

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
  });

  final String id;
  final DateTime createdAt;
  final String status;
  final List<CustomerOrderItem> items;
  final String addressTitle;
  final int bonusEarned;
  final int? totalAmountUzs;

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
