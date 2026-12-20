/// Филиал ресторана (для самовывоза / заказа в ресторане).
class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.address,
    this.latitude,
    this.longitude,
    this.paymeUrl = '',
    this.clickUrl = '',
    this.openTime = '',
    this.closeTime = '',
    this.isOpen = true,
  });

  final String id;
  final String name;
  final String address;
  final double? latitude;
  final double? longitude;
  final String paymeUrl;
  final String clickUrl;

  /// Часы работы "HH:MM"; пусто — круглосуточно.
  final String openTime;
  final String closeTime;

  /// Открыт ли сейчас (по данным сервера на момент загрузки).
  final bool isOpen;

  String get hoursText =>
      openTime.isNotEmpty && closeTime.isNotEmpty ? '$openTime–$closeTime' : '';

  bool get hasLocation => latitude != null && longitude != null;
}

/// Как клиент получит заказ.
enum OrderType {
  delivery('delivery'),
  pickup('pickup'),
  dineIn('dine_in');

  const OrderType(this.apiValue);

  final String apiValue;

  bool get isDelivery => this == OrderType.delivery;
}
