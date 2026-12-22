import 'dart:convert';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../config/app_config.dart';
import '../models/address.dart';
import '../models/banner_item.dart';
import '../models/branch.dart';
import '../models/cart_selection.dart';
import '../models/customer_order.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../utils/api_messages.dart';

class OrderPlacementResult {
  const OrderPlacementResult({
    required this.ok,
    this.error,
    this.orderNumber,
    this.totalUzs,
  });

  final bool ok;
  final String? error;

  /// Номер заказа (externalId), например UZB-20261112-123.
  final String? orderNumber;
  final int? totalUzs;
}

/// Филиал, в который уйдёт заказ, и его ссылки на оплату картой.
class BranchPaymentInfo {
  const BranchPaymentInfo({
    required this.id,
    required this.name,
    required this.paymeUrl,
    required this.clickUrl,
  });

  final String id;
  final String name;
  final String paymeUrl;
  final String clickUrl;

  bool get hasPaymentLinks => paymeUrl.isNotEmpty || clickUrl.isNotEmpty;
}

class BranchResolveResult {
  const BranchResolveResult({this.branch, this.error});

  /// null — филиалы не настроены (используется общая оплата).
  final BranchPaymentInfo? branch;
  final String? error;

  bool get ok => error == null;
}

class PlumPaymentStartResult {
  const PlumPaymentStartResult({
    required this.ok,
    this.error,
    this.session,
    this.transactionId,
    this.otpSentPhone,
  });

  final bool ok;
  final String? error;
  final int? session;
  final int? transactionId;
  final String? otpSentPhone;
}

class PaymentMethodAvailability {
  const PaymentMethodAvailability({
    required this.cashEnabled,
    required this.cardEnabled,
    required this.cardPaymentText,
  });

  final bool cashEnabled;
  final bool cardEnabled;
  final String cardPaymentText;
}

class AppActionResult {
  const AppActionResult({
    required this.ok,
    this.error,
    this.requiresOtp = false,
    this.requestToken,
    this.phone,
  });

  final bool ok;
  final String? error;
  final bool requiresOtp;
  final String? requestToken;
  final String? phone;
}

class _ApiResult {
  const _ApiResult({
    required this.ok,
    required this.statusCode,
    this.error,
    this.data,
  });

  final bool ok;
  final int statusCode;
  final String? error;
  final Map<String, dynamic>? data;
}

String _resolveAdminUrl(String? value) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  if (trimmed.startsWith('/')) {
    return '${AppConfig.adminBaseUrl}$trimmed';
  }
  return '${AppConfig.adminBaseUrl}/$trimmed';
}

num _parseNum(dynamic value, [num fallback = 0]) {
  if (value is num) return value;
  final raw = value?.toString().trim() ?? '';
  if (raw.isEmpty) return fallback;
  final normalized = raw.replaceAll(RegExp(r'\s+'), '').replaceAll(',', '.');
  return num.tryParse(normalized) ?? fallback;
}

class AppState extends ChangeNotifier {
  static const _prefsLocale = 'app.locale';
  static const _prefsAuthorized = 'user.authorized';
  static const _prefsCustomerName = 'user.name';
  static const _prefsCustomerPhone = 'user.phone';
  static const _prefsCustomerId = 'user.id';
  static const _prefsCustomerToken = 'user.token';
  static const _prefsBonusBalance = 'user.bonus_balance';
  static const _prefsCart = 'user.cart';
  static const _prefsFavorites = 'user.favorites';
  static const _prefsAddresses = 'user.addresses';
  static const _prefsTransactions = 'user.bonus_transactions';
  static const _prefsOrders = 'user.orders';
  static const _prefsCatalog = 'catalog.cache.v3';
  static const _prefsOnboardingSeen = 'app.onboarding_seen';

  Locale? _locale;
  bool _authorized = false;
  int? _customerId;
  String _customerToken = '';
  String _customerName = '';
  String _customerPhone = '';
  int _bonusBalance = 0;
  String _cafeName = 'Uzbur';
  String _currency = '';
  int _deliveryFeeUzs = 0;
  int _minOrderUzs = 0;
  String _venueAddress = '';
  String _workHours = '';
  String _supportPhone = '';
  bool _cardPaymentEnabled = true;
  bool _cashPaymentEnabled = true;
  String _cardPaymentText = '';
  bool _onboardingSeen = false;
  String _splashImageUrl = AppConfig.local
      ? ''
      : 'https://storage.googleapis.com/uxpilot-auth.appspot.com/ae7200cc90-a1e0c325e866593778d7.png';
  String _splashTitleRu = '';
  String _splashTitleUz = '';
  String _splashSubtitleRu = '';
  String _splashSubtitleUz = '';
  bool _splashShowOnce = true;
  final Map<String, int> _cart = <String, int>{};
  final Set<String> _favoriteProductIds = <String>{};
  List<Category> _categories = <Category>[];
  List<Product> _products = <Product>[];
  // A disk snapshot is not evidence that an item is still for sale.
  bool _catalogVerified = false;
  bool _initialCatalogFailed = false;
  bool get initialCatalogFailed => _initialCatalogFailed;
  Map<String, Product> _availableProducts = const {};
  Product? productById(String id) => _availableProducts[id];
  bool hasProduct(String id) => productById(id) != null;

  bool _validCartLine(String key) {
    final product = _availableProducts[CartSelection.productIdOfKey(key)];
    return product != null && CartSelection.fromKey(key).isValidFor(product);
  }

  List<BannerItem> _banners = const <BannerItem>[];
  final List<Address> _addresses = <Address>[];
  final _transactions = <BonusTransaction>[];
  List<BonusTransaction> get transactions => List.unmodifiable(_transactions);
  int earnedFor(String id) => _transactions
      .where((row) => row.externalId == id && row.type == 'earned')
      .fold(0, (sum, row) => sum + row.amount);
  final List<CustomerOrder> _orders = <CustomerOrder>[];

  // Use Flutter's full preference list when no supported in-app choice is set.
  Locale get locale {
    final selected = _locale;
    return basicLocaleListResolution(
      selected == null
          ? WidgetsBinding.instance.platformDispatcher.locales
          : [selected],
      AppLocalizations.supportedLocales,
    );
  }

  void systemLocalesChanged() {
    if (_locale != null) return;
    _refreshLocalizedCatalog();
    notifyListeners();
    loadRemoteCatalog();
  }

  AppLocalizations get _strings => lookupAppLocalizations(locale);

  bool get authorized => _authorized;
  int? get customerId => _customerId;
  String get customerToken => _customerToken;
  String get customerName =>
      !_authorized || _customerName.isEmpty ? _strings.guest : _customerName;
  // The existing order API uses a fixed guest name regardless of UI language.
  String get _orderCustomerName =>
      _customerName.isEmpty ? 'Гость' : _customerName;
  String get customerPhone => _customerPhone;
  int get bonusBalance => _bonusBalance;
  String get cafeName => _cafeName;
  String get currency => _currency;
  int get deliveryFeeUzs => _deliveryFeeUzs;
  int get minOrderUzs => _minOrderUzs;
  String get venueAddress => _venueAddress;
  String get workHours => _workHours;
  String get supportPhone => _supportPhone;
  bool get cardPaymentEnabled => _cardPaymentEnabled;
  bool get cashPaymentEnabled => _cashPaymentEnabled;
  String get cardPaymentText => _cardPaymentText;
  bool get shouldShowOnboarding => !_splashShowOnce || !_onboardingSeen;
  String get splashImageUrl => _splashImageUrl;
  String get splashTitleRu => _splashTitleRu;
  String get splashTitleUz => _splashTitleUz;
  String get splashSubtitleRu => _splashSubtitleRu;
  String get splashSubtitleUz => _splashSubtitleUz;
  bool get splashShowOnce => _splashShowOnce;

  Map<String, int> get cart => Map.unmodifiable(_cart);
  Set<String> get favoriteProductIds =>
      Set.unmodifiable(_favoriteProductIds.where(hasProduct));
  List<Address> get addresses => List.unmodifiable(_addresses);
  List<CustomerOrder> get orders => List.unmodifiable(_orders);
  List<Category> get categories =>
      _catalogVerified ? List.unmodifiable(_categories) : const [];
  List<Product> get products =>
      _catalogVerified ? List.unmodifiable(_products) : const [];
  List<BannerItem> get banners =>
      _catalogVerified ? List.unmodifiable(_banners) : const [];

  Future<void> markOnboardingSeen() async {
    if (_onboardingSeen && _splashShowOnce) return;
    _onboardingSeen = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsOnboardingSeen, true);
  }

  List<Product> productsByCategory(String categoryId) {
    return products
        .where((product) => product.categoryId == categoryId)
        .toList();
  }

  Address? get defaultAddress {
    for (final address in _addresses) {
      if (address.isDefault) return address;
    }
    return _addresses.isEmpty ? null : _addresses.first;
  }

  int get cartItemsCount {
    if (!_catalogVerified) return 0;
    var total = 0;
    for (final qty in _cart.values) {
      total += qty;
    }
    return total;
  }

  int get cartSubtotalUzs {
    var total = 0;
    for (final line in cartLines) {
      total += line.totalUzs;
    }
    return total;
  }

  /// Позиции корзины. Позиции с удалёнными товарами/опциями пропускаются.
  List<CartLineView> get cartLines {
    if (!_catalogVerified) return const [];
    final lines = <CartLineView>[];
    for (final entry in _cart.entries) {
      final product =
          _availableProducts[CartSelection.productIdOfKey(entry.key)];
      if (product == null || entry.value <= 0) continue;
      final selection = CartSelection.fromKey(entry.key);
      if (!selection.isValidFor(product)) continue;
      lines.add(
        CartLineView(
          key: entry.key,
          product: product,
          selection: selection,
          quantity: entry.value,
        ),
      );
    }
    return lines;
  }

  /// Сколько единиц товара в корзине (во всех вариантах).
  int cartQuantityOf(String productId) {
    if (!hasProduct(productId)) return 0;
    var total = 0;
    for (final entry in _cart.entries) {
      if (CartSelection.productIdOfKey(entry.key) == productId) {
        total += entry.value;
      }
    }
    return total;
  }

  /// Доставка платная только при доставке курьером.
  int get cartDeliveryFeeUzs =>
      _orderType.isDelivery && cartLines.isNotEmpty ? deliveryFeeUzs : 0;

  int get cartTotalUzs => cartSubtotalUzs + cartDeliveryFeeUzs;

  // ---- Способ получения: доставка / самовывоз / в ресторане ----
  OrderType _orderType = OrderType.delivery;
  String? _selectedBranchId;
  List<Branch> _branches = const [];
  bool _branchesLoading = false;

  OrderType get orderType => _orderType;
  List<Branch> get branches => _branches;
  bool get branchesLoading => _branchesLoading;

  Branch? get selectedBranch {
    for (final branch in _branches) {
      if (branch.id == _selectedBranchId) return branch;
    }
    return null;
  }

  void setOrderType(OrderType type) {
    if (_orderType == type) return;
    _orderType = type;
    notifyListeners();
  }

  void selectBranch(String id) {
    _selectedBranchId = id;
    notifyListeners();
  }

  Future<void> loadBranches() async {
    if (_branchesLoading) return;
    _branchesLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.adminBaseUrl}/api/public/branches'),
        headers: _jsonHeaders(),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final payload =
            jsonDecode(utf8.decode(response.bodyBytes))
                as Map<String, dynamic>?;
        _branches = ((payload?['items'] as List<dynamic>?) ?? const []).map((
          raw,
        ) {
          final map = raw as Map<String, dynamic>;
          return Branch(
            id: '${map['id']}',
            name: map['name']?.toString() ?? '',
            address: map['address']?.toString() ?? '',
            latitude: (map['latitude'] as num?)?.toDouble(),
            longitude: (map['longitude'] as num?)?.toDouble(),
            paymeUrl: map['paymeUrl']?.toString().trim() ?? '',
            clickUrl: map['clickUrl']?.toString().trim() ?? '',
            openTime: map['openTime']?.toString() ?? '',
            closeTime: map['closeTime']?.toString() ?? '',
            isOpen: map['isOpen'] != false,
          );
        }).toList();
        if (selectedBranch == null && _branches.length == 1) {
          _selectedBranchId = _branches.first.id;
        }
      }
    } catch (_) {
      // Нет сети — список останется прежним.
    } finally {
      _branchesLoading = false;
      notifyListeners();
    }
  }

  /// Адрес / филиал для тела заказа в зависимости от способа получения.
  Map<String, Object?>? _fulfillmentPayload() {
    if (_orderType.isDelivery) {
      final address = defaultAddress;
      if (address == null) return null;
      return {
        'orderType': _orderType.apiValue,
        'address': {
          'title': address.title,
          'addressLine': address.addressLine,
          'entrance': address.entrance,
          'floor': address.floor,
          'comment': address.comment,
          'latitude': address.latitude,
          'longitude': address.longitude,
        },
      };
    }
    final branch = selectedBranch;
    if (branch == null) return null;
    return {
      'orderType': _orderType.apiValue,
      'branchId': int.tryParse(branch.id) ?? branch.id,
    };
  }

  String get _fulfillmentError =>
      _orderType.isDelivery ? _strings.chooseAddress : _strings.chooseBranch;

  PaymentMethodAvailability get paymentAvailability =>
      PaymentMethodAvailability(
        cashEnabled: _cashPaymentEnabled,
        cardEnabled: !AppConfig.local && _cardPaymentEnabled,
        cardPaymentText: _cardPaymentText,
      );

  void setLocale(Locale? locale) {
    _locale = locale != null && AppLocalizations.delegate.isSupported(locale)
        ? locale
        : null;
    _refreshLocalizedCatalog();
    notifyListeners();
    _persistUserState();
    loadRemoteCatalog();
  }

  void _setAuthorizedLocally(
    bool value, {
    int? customerId,
    String token = '',
    String? name,
    String? phone,
  }) {
    _authorized = value;
    _customerId = value ? customerId : null;
    _customerToken = value ? token : '';
    _customerName = value ? name?.trim() ?? '' : '';
    _customerPhone = value ? (phone?.trim() ?? '') : '';
    if (!value) {
      _bonusBalance = 0;
      _addresses.clear();
      _orders.clear();
      _transactions.clear();
    }
  }

  Future<void> logout() async {
    _setAuthorizedLocally(false);
    await (await SharedPreferences.getInstance()).remove(_pendingCheckout);
    notifyListeners();
    await _persistUserState();
  }

  Future<AppActionResult> deleteAccount() async {
    if (_customerToken.isEmpty) {
      return AppActionResult(ok: false, error: _strings.signInFirst);
    }
    final token = _customerToken;
    final response = await _deleteRemote(
      '/api/public/account',
      body: const {'confirmDeletion': true},
    );
    if (!response.ok || response.data?['deleted'] != true) {
      return AppActionResult(
        ok: false,
        error: response.error ?? _strings.accountDeleteFailed,
      );
    }
    if (token != _customerToken) return const AppActionResult(ok: true);
    _cart.clear();
    _favoriteProductIds.clear();
    await logout();
    return const AppActionResult(ok: true);
  }

  Future<AppActionResult> registerCustomer({
    required String name,
    required String phone,
    required String password,
    String otp = '',
    String requestToken = '',
  }) async {
    if (name.trim().isEmpty) {
      return AppActionResult(ok: false, error: _strings.nameRequired);
    }
    if (!validPhone(phone)) {
      return AppActionResult(ok: false, error: _strings.fullPhoneRequired);
    }
    if (password.trim().length < 4) {
      return AppActionResult(ok: false, error: _strings.passwordShort);
    }
    final normalizedPhone = _normalizePhone(phone);
    final response = await _postJson('/api/public/auth/register', {
      'fullName': name.trim(),
      'phone': normalizedPhone,
      'password': password.trim(),
      if (otp.trim().isNotEmpty) 'otp': otp.trim(),
      if (requestToken.trim().isNotEmpty) 'requestToken': requestToken.trim(),
    });
    if (!response.ok) return AppActionResult(ok: false, error: response.error);
    if (_truthy(response.data?['requiresOtp'])) {
      return AppActionResult(
        ok: true,
        requiresOtp: true,
        requestToken:
            response.data?['requestToken']?.toString() ??
            response.data?['request_token']?.toString(),
        phone: response.data?['phone']?.toString(),
      );
    }
    final token = response.data?['token']?.toString() ?? '';
    if (otp.trim().isEmpty) {
      if (token.isNotEmpty) {
        await _deleteRemoteWithToken('/api/public/auth/session', token);
      }
      return AppActionResult(ok: false, error: _strings.otpMissing);
    }
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (token.isEmpty || account == null) {
      return AppActionResult(ok: false, error: _strings.registrationFailed);
    }
    await _applyRemoteAccount(account, token: token);
    return const AppActionResult(ok: true);
  }

  static bool validPhone(String value) =>
      RegExp(r'^\+998\d{9}$').hasMatch(value.replaceAll(RegExp(r'[ ()-]'), ''));
  Future<AppActionResult> loginCustomer({
    required String phone,
    required String password,
    String otp = '',
    String requestToken = '',
  }) async {
    if (!validPhone(phone) || password.trim().isEmpty) {
      return const AppActionResult(ok: false);
    }
    final response = await _postJson('/api/public/auth/login', {
      'phone': _normalizePhone(phone),
      'password': password.trim(),
      if (otp.trim().isNotEmpty) 'otp': otp.trim(),
      if (requestToken.trim().isNotEmpty) 'requestToken': requestToken.trim(),
    });
    if (!response.ok) return AppActionResult(ok: false, error: response.error);
    if (_truthy(response.data?['requiresOtp'])) {
      return AppActionResult(
        ok: true,
        requiresOtp: true,
        requestToken:
            response.data?['requestToken']?.toString() ??
            response.data?['request_token']?.toString(),
        phone: response.data?['phone']?.toString(),
      );
    }
    final token = response.data?['token']?.toString() ?? '';
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (token.isEmpty || account == null) {
      return AppActionResult(ok: false, error: _strings.loginFailed);
    }
    await _applyRemoteAccount(account, token: token);
    return const AppActionResult(ok: true);
  }

  Future<AppActionResult> updateCustomerProfile({
    required String name,
    required String phone,
  }) async {
    if (_customerToken.isEmpty) {
      return AppActionResult(ok: false, error: _strings.signInFirst);
    }
    final response = await _putJson('/api/public/account', {
      'fullName': name.trim(),
      'phone': _normalizePhone(phone),
    });
    if (!response.ok) return AppActionResult(ok: false, error: response.error);
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (account == null) {
      return AppActionResult(ok: false, error: _strings.profileSaveFailed);
    }
    await _applyRemoteAccount(account, token: _customerToken);
    return const AppActionResult(ok: true);
  }

  Future<AppActionResult> addAddress(Address address) async {
    final response = await _postJson('/api/public/account/addresses', {
      'title': address.title,
      'addressLine': address.addressLine,
      'entrance': address.entrance,
      'floor': address.floor,
      'comment': address.comment,
      'latitude': address.latitude,
      'longitude': address.longitude,
      'isDefault': address.isDefault,
    });
    if (!response.ok) return AppActionResult(ok: false, error: response.error);
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (account == null) {
      return AppActionResult(ok: false, error: _strings.addressSaveFailed);
    }
    await _applyRemoteAccount(account, token: _customerToken);
    return const AppActionResult(ok: true);
  }

  Future<AppActionResult> updateAddress(Address address) async {
    final response =
        await _putJson('/api/public/account/addresses/${address.id}', {
          'title': address.title,
          'addressLine': address.addressLine,
          'entrance': address.entrance,
          'floor': address.floor,
          'comment': address.comment,
          'latitude': address.latitude,
          'longitude': address.longitude,
          'isDefault': address.isDefault,
        });
    if (!response.ok) return AppActionResult(ok: false, error: response.error);
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (account == null) {
      return AppActionResult(ok: false, error: _strings.addressUpdateFailed);
    }
    await _applyRemoteAccount(account, token: _customerToken);
    return const AppActionResult(ok: true);
  }

  Future<AppActionResult> removeAddress(String id) async {
    final response = await _deleteRemote('/api/public/account/addresses/$id');
    if (!response.ok) return AppActionResult(ok: false, error: response.error);
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (account == null) {
      return AppActionResult(ok: false, error: _strings.addressDeleteFailed);
    }
    await _applyRemoteAccount(account, token: _customerToken);
    return const AppActionResult(ok: true);
  }

  Future<AppActionResult> setDefaultAddress(String id) async {
    Address? current;
    for (final item in _addresses) {
      if (item.id == id) {
        current = item;
        break;
      }
    }
    if (current == null) {
      return AppActionResult(ok: false, error: _strings.addressNotFound);
    }
    return updateAddress(current.copyWith(isDefault: true));
  }

  Future<bool> refreshCustomerAccount({bool notifyOnFailure = false}) async {
    if (_customerToken.isEmpty) return false;
    final response = await _getJson('/api/public/account');
    if (!response.ok) {
      if (response.statusCode == 401) {
        await logout();
      } else if (notifyOnFailure) {
        notifyListeners();
      }
      return false;
    }
    final account = response.data?['account'] as Map<String, dynamic>?;
    if (account == null) return false;
    await _applyRemoteAccount(account, token: _customerToken);
    return true;
  }

  Future<void> _applyRemoteAccount(
    Map<String, dynamic> account, {
    required String token,
  }) async {
    final customer = account['customer'] as Map<String, dynamic>? ?? const {};
    final addressesRaw = account['addresses'] as List<dynamic>? ?? const [];
    final ordersRaw = account['orders'] as List<dynamic>? ?? const [];
    _setAuthorizedLocally(
      true,
      customerId: (customer['id'] as num?)?.toInt(),
      token: token,
      name: customer['fullName']?.toString(),
      phone: customer['phone']?.toString(),
    );
    _bonusBalance = ((customer['bonusBalance'] as num?) ?? 0).round();
    _addresses
      ..clear()
      ..addAll(
        addressesRaw.map(
          (item) => _addressFromJson(item as Map<String, dynamic>),
        ),
      );
    _transactions
      ..clear()
      ..addAll(
        ((account['bonusTransactions'] as List?) ?? const []).map(
          (e) => BonusTransaction.fromJson(e),
        ),
      );
    _orders
      ..clear()
      ..addAll(
        ordersRaw.map((item) => _orderFromJson(item as Map<String, dynamic>)),
      );
    notifyListeners();
    await _persistUserState();
  }

  String? addToCart(
    Product product, {
    int qty = 1,
    CartSelection selection = CartSelection.empty,
  }) {
    return addCartLine(selection.keyFor(product.id), qty: qty);
  }

  void removeFromCart(
    Product product, {
    int qty = 1,
    CartSelection selection = CartSelection.empty,
  }) {
    removeCartLine(selection.keyFor(product.id), qty: qty);
  }

  // Each portion/modifier combination has its own line but shares the SKU's stock.
  String? addCartLine(String key, {int qty = 1}) {
    if (qty <= 0 || !_validCartLine(key)) return _strings.cartMenuChanged;
    final product = _availableProducts[CartSelection.productIdOfKey(key)]!;
    final error = _stockError(product, extra: qty);
    if (error != null) return error;
    _cart.update(key, (v) => v + qty, ifAbsent: () => qty);
    notifyListeners();
    _persistUserState();
    return null;
  }

  String? _stockError(Product product, {int extra = 0}) {
    final stock = product.stock;
    return stock != null && cartQuantityOf(product.id) + extra > stock
        ? _strings.stockShort(product.title)
        : null;
  }

  void removeCartLine(String key, {int qty = 1}) {
    if (qty <= 0) return;
    final current = _cart[key];
    if (current == null) return;
    final next = current - qty;
    if (next <= 0) {
      _cart.remove(key);
    } else {
      _cart[key] = next;
    }
    notifyListeners();
    _persistUserState();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart.clear();
    notifyListeners();
    _persistUserState();
  }

  Future<OrderPlacementResult>? _placing;
  Future<OrderPlacementResult> placeOrder(List<Product> products) {
    return _placing ??= _placeCash(
      products,
    ).whenComplete(() => _placing = null);
  }

  Future<OrderPlacementResult> _placeCash(List<Product> products) async {
    return _submitOrder(
      products,
      payment: const {'method': 'cash', 'provider': '', 'status': 'pending'},
    );
  }

  /// Заказ с оплатой по ссылке филиала (Payme / Click). Оплата подтверждается кассой.
  Future<OrderPlacementResult> placeLinkPaymentOrder(
    List<Product> products, {
    required String provider,
  }) async {
    return _submitOrder(
      products,
      payment: {'method': 'card', 'provider': provider, 'status': 'pending'},
    );
  }

  /// Определяет филиал по выбранному адресу доставки (как при оформлении заказа).
  Future<BranchResolveResult> resolveBranchForCheckout() async {
    if (!_orderType.isDelivery) {
      final branch = selectedBranch;
      if (branch == null) {
        return BranchResolveResult(error: _strings.chooseBranch);
      }
      return BranchResolveResult(
        branch: BranchPaymentInfo(
          id: branch.id,
          name: branch.name,
          paymeUrl: branch.paymeUrl,
          clickUrl: branch.clickUrl,
        ),
      );
    }
    final address = defaultAddress;
    if (address == null) {
      return BranchResolveResult(error: _strings.chooseAddress);
    }
    final uri = Uri.parse(
      '${AppConfig.adminBaseUrl}/api/public/branches/resolve',
    );
    try {
      final response = await http.post(
        uri,
        headers: _jsonHeaders(),
        body: jsonEncode({
          'latitude': address.latitude,
          'longitude': address.longitude,
        }),
      );
      final payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>?;
      if (response.statusCode == 404) {
        // Старый сервер без филиалов — работаем как раньше.
        return const BranchResolveResult();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return BranchResolveResult(
          error: _strings.apiError(
            payload?['error'],
            status: response.statusCode,
            fallback: _strings.branchResolveFailed,
          ),
        );
      }
      final branch = payload?['branch'] as Map<String, dynamic>?;
      if (branch == null) return const BranchResolveResult();
      return BranchResolveResult(
        branch: BranchPaymentInfo(
          id: '${branch['id']}',
          name: branch['name']?.toString() ?? '',
          paymeUrl: branch['paymeUrl']?.toString().trim() ?? '',
          clickUrl: branch['clickUrl']?.toString().trim() ?? '',
        ),
      );
    } catch (_) {
      return BranchResolveResult(error: _strings.branchResolveFailed);
    }
  }

  // Never submit only the remaining lines of a previously confirmed basket.
  Future<String?> _checkBasket(
    List<Product> confirmed, {
    bool checkStock = true,
  }) async {
    final before = Map.of(_cart);
    final amount = cartTotalUzs;
    if (!await loadRemoteCatalog(forceRefresh: true)) {
      return _strings.catalogRefreshFailed;
    }
    if (before.isEmpty ||
        confirmed.any((p) => !hasProduct(p.id)) ||
        !mapEquals(before, _cart) ||
        amount != cartTotalUzs ||
        cartLines.length != _cart.length) {
      return _strings.cartMenuChanged;
    }
    return checkStock ? _basketStockError : null;
  }

  String? get _basketStockError {
    for (final id in _cart.keys.map(CartSelection.productIdOfKey).toSet()) {
      final product = _availableProducts[id];
      if (product == null) return _strings.cartMenuChanged;
      final error = _stockError(product);
      if (error != null) return error;
    }
    return null;
  }

  Future<PlumPaymentStartResult> startPlumPayment({
    required List<Product> products,
    required int amountUzs,
    required String cardNumber,
    required String expireDate,
  }) async {
    final error = await _checkBasket(products);
    if (error != null || amountUzs != cartTotalUzs) {
      return PlumPaymentStartResult(
        ok: false,
        error: error ?? _strings.checkOrderTotal,
      );
    }
    final extraId = 'UZBUR-${DateTime.now().millisecondsSinceEpoch}';
    final uri = Uri.parse(
      '${AppConfig.adminBaseUrl}/api/public/payments/plum/start',
    );
    try {
      final response = await http.post(
        uri,
        headers: _jsonHeaders(includeAuth: true),
        body: jsonEncode({
          'amount': amountUzs,
          'cardNumber': cardNumber,
          'expireDate': expireDate,
          'extraId': extraId,
          'transactionData': 'Uzbur mobile order $extraId',
        }),
      );
      final payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>?;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return PlumPaymentStartResult(
          ok: false,
          error: _strings.apiError(
            payload?['error'],
            status: response.statusCode,
            fallback: _strings.paymentStartFailed,
          ),
        );
      }
      final result = payload?['result'] as Map<String, dynamic>? ?? const {};
      return PlumPaymentStartResult(
        ok: true,
        session: (result['session'] as num?)?.toInt(),
        transactionId: (result['transactionId'] as num?)?.toInt(),
        otpSentPhone: result['otpSentPhone']?.toString(),
      );
    } catch (_) {
      return PlumPaymentStartResult(
        ok: false,
        error: _strings.paymentStartFailed,
      );
    }
  }

  Future<OrderPlacementResult> confirmPlumPaymentAndPlaceOrder({
    required List<Product> products,
    required int session,
    required String otp,
  }) async {
    final error = await _checkBasket(products);
    if (error != null) return OrderPlacementResult(ok: false, error: error);
    final fulfillment = _fulfillmentPayload();
    if (fulfillment == null) {
      return OrderPlacementResult(ok: false, error: _fulfillmentError);
    }
    final items = _buildOrderItems(products);
    if (items.isEmpty) {
      return OrderPlacementResult(ok: false, error: _strings.addProducts);
    }

    final uri = Uri.parse(
      '${AppConfig.adminBaseUrl}/api/public/payments/plum/confirm',
    );
    try {
      final response = await http.post(
        uri,
        headers: _jsonHeaders(includeAuth: true),
        body: jsonEncode({
          'session': session,
          'otp': otp,
          'customerName': _orderCustomerName,
          'customerPhone': _customerPhone,
          ...fulfillment,
          'items': _orderPayloadItems(),
        }),
      );
      final payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>?;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return OrderPlacementResult(
          ok: false,
          error: _strings.apiError(
            payload?['error'],
            status: response.statusCode,
            fallback: _strings.paymentConfirmFailed,
          ),
        );
      }
      final placedOrder = payload?['order'] as Map<String, dynamic>?;
      await _applyPlacedOrderResponse(placedOrder);
      return OrderPlacementResult(
        ok: true,
        orderNumber: placedOrder?['externalId']?.toString(),
        totalUzs: (placedOrder?['total'] as num?)?.round(),
      );
    } catch (_) {
      return OrderPlacementResult(
        ok: false,
        error: _strings.paymentConfirmFailed,
      );
    }
  }

  static const _pendingCheckout = 'user.pending_cash';
  Future<String?> _requestKey(String body, {required bool allowNew}) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_pendingCheckout);
    if (saved != null) {
      final request = jsonDecode(saved) as Map;
      if (request['body'] == body) return request['key'] as String;
    }
    if (!allowNew) return null;
    final random = Random.secure();
    final key = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await prefs.setString(
      _pendingCheckout,
      jsonEncode({'key': key, 'body': body}),
    );
    return key;
  }

  Future<OrderPlacementResult> _submitOrder(
    List<Product> products, {
    required Map<String, Object?> payment,
  }) async {
    if (_cart.isEmpty || products.isEmpty) {
      return OrderPlacementResult(ok: false, error: _strings.cartEmpty);
    }
    final cash = payment['method'] == 'cash';
    final error = await _checkBasket(products, checkStock: !cash);
    if (error != null) return OrderPlacementResult(ok: false, error: error);
    final stockError = _basketStockError;
    final fulfillment = _fulfillmentPayload();
    if (fulfillment == null) {
      return OrderPlacementResult(
        ok: false,
        error: stockError ?? _fulfillmentError,
      );
    }

    final items = _buildOrderItems(products);
    if (items.isEmpty) {
      return OrderPlacementResult(ok: false, error: _strings.addProducts);
    }

    final uri = Uri.parse('${AppConfig.adminBaseUrl}/api/public/orders');
    try {
      final body = jsonEncode({
        'customerName': _orderCustomerName,
        'customerPhone': _customerPhone,
        ...fulfillment,
        'payment': payment,
        'items': _orderPayloadItems(),
      });
      // A lost cash response may itself have depleted the last unit. Only
      // retry an identical pending request with its original idempotency key.
      final key = cash
          ? await _requestKey(body, allowNew: stockError == null)
          : null;
      if (key == null && stockError != null) {
        return OrderPlacementResult(ok: false, error: stockError);
      }
      final response = await http.post(
        uri,
        headers: {..._jsonHeaders(includeAuth: true), 'Idempotency-Key': ?key},
        body: body,
      );

      final payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>?;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (cash && payload?['error'] == 'Недостаточно товара на складе') {
          await (await SharedPreferences.getInstance()).remove(
            _pendingCheckout,
          );
        }
        return OrderPlacementResult(
          ok: false,
          error: _strings.apiError(
            payload?['error'],
            status: response.statusCode,
            fallback: _strings.orderFailed,
          ),
        );
      }

      final placedOrder = payload?['order'] as Map<String, dynamic>?;
      await _applyPlacedOrderResponse(placedOrder);
      if (cash) {
        await (await SharedPreferences.getInstance()).remove(_pendingCheckout);
      }
      return OrderPlacementResult(
        ok: true,
        orderNumber: placedOrder?['externalId']?.toString(),
        totalUzs: (placedOrder?['total'] as num?)?.round(),
      );
    } catch (_) {
      return OrderPlacementResult(ok: false, error: _strings.orderSendFailed);
    }
  }

  List<CustomerOrderItem> _buildOrderItems(List<Product> products) {
    return cartLines
        .map(
          (line) => CustomerOrderItem(
            productId: line.product.id,
            title: line.product.title,
            priceUzs: line.unitPriceUzs,
            quantity: line.quantity,
          ),
        )
        .toList();
  }

  List<Map<String, Object?>> _orderPayloadItems() {
    final items = <Map<String, Object?>>[];
    for (final line in cartLines) {
      final productId = int.tryParse(line.product.id) ?? 0;
      if (productId <= 0) continue;
      final portionId = int.tryParse(line.selection.portionId ?? '');
      items.add({
        'productId': productId,
        'quantity': line.quantity,
        'portionId': ?portionId,
        if (line.selection.modifiers.isNotEmpty)
          'modifiers': line.selection.modifiers.entries
              .map((e) => {'id': int.tryParse(e.key) ?? 0, 'quantity': e.value})
              .toList(),
      });
    }
    return items;
  }

  Future<void> _applyPlacedOrderResponse(Map<String, dynamic>? order) async {
    final payload = order ?? const <String, dynamic>{};
    final createdAtRaw = payload['createdAt']?.toString();
    final createdAt = createdAtRaw == null
        ? DateTime.now()
        : DateTime.tryParse(createdAtRaw) ?? DateTime.now();

    final orderId = payload['externalId']?.toString().trim();
    final addressText = payload['addressText']?.toString().trim() ?? '';
    final items = ((payload['items'] as List<dynamic>?) ?? const []).map((
      item,
    ) {
      final map = item as Map<String, dynamic>;
      return CustomerOrderItem(
        selection: CustomerOrderItem.selectionFrom(map),
        titleUz: map['titleUz']?.toString() ?? '',
        requiresSelection: map['requiresSelection'] == true,
        productId: '${map['productId']}',
        title: map['title']?.toString() ?? '',
        priceUzs: _parseNum(map['price']).round(),
        quantity: _parseNum(map['quantity']).round(),
      );
    }).toList();

    // Бонусы не прибавляем сразу: сервер начисляет их только после доставки
    // (Delivered / Closed в iiko), баланс обновится из аккаунта.
    _orders.insert(
      0,
      CustomerOrder(
        id: orderId?.isNotEmpty == true
            ? orderId!
            : 'LB-${DateTime.now().millisecondsSinceEpoch}',
        createdAt: createdAt,
        status: payload['status']?.toString() ?? 'new',
        items: items,
        addressTitle: addressText.isNotEmpty
            ? addressText
            : (defaultAddress?.title ?? ''),
        bonusEarned: 0,
        orderType: payload['orderType'] ?? 'delivery',
        paymentStatus: payload['paymentStatus'] ?? '',
        totalAmountUzs: ((payload['total'] as num?) ?? 0).round(),
      ),
    );
    _cart.clear();
    notifyListeners();
    await _persistUserState();
    if (_customerToken.isNotEmpty) {
      await refreshCustomerAccount();
    }
  }

  bool _repeating = false;

  // Build a complete draft before changing the cart. Never submit an order here.
  Future<AppActionResult> repeatOrder(CustomerOrder order) async {
    if (_repeating) return const AppActionResult(ok: false);
    _repeating = true;
    try {
      if (!await loadRemoteCatalog(forceRefresh: true)) {
        return AppActionResult(ok: false, error: _strings.catalogRefreshFailed);
      }
      final byId = {for (final product in products) product.id: product};
      final draft = Map.of(_cart);
      for (final item in order.items) {
        final product = byId[item.productId];
        final qty = draft.entries
            .where((e) => CartSelection.productIdOfKey(e.key) == item.productId)
            .fold(item.quantity, (sum, e) => sum + e.value);
        if (product == null ||
            item.quantity < 1 ||
            (product.stock != null && qty > product.stock!)) {
          return AppActionResult(
            ok: false,
            error: _strings.stockShort(orderItemTitle(item)),
          );
        }
        final selection = item.selection.withAutoOptions(product);
        if (item.requiresSelection ||
            !item.selection.isValidFor(product) ||
            selection.keyFor(product.id) != item.selection.keyFor(product.id) ||
            (product.portions.length > 1 && selection.portionId == null) ||
            product.modifierGroups.any((g) {
              var count = 0;
              for (final option in g.options) {
                final n = selection.modifiers[option.id] ?? 0;
                if (n < 0 || n > option.maxQty) return true;
                count += n;
              }
              return count < g.minQty || count > g.maxQty;
            })) {
          return AppActionResult(
            ok: false,
            error: _strings.selectAgain(product.title),
          );
        }
        draft.update(
          selection.keyFor(product.id),
          (n) => n + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
      if (order.items.isEmpty) return const AppActionResult(ok: false);
      _cart.addAll(draft);
      notifyListeners();
      await _persistUserState();
      return const AppActionResult(ok: true);
    } finally {
      _repeating = false;
    }
  }

  Map<String, String> _jsonHeaders({bool includeAuth = false}) {
    return {
      'Content-Type': 'application/json',
      if (AppConfig.mobileApiKey.isNotEmpty)
        'x-api-key': AppConfig.mobileApiKey,
      if (includeAuth && _customerToken.isNotEmpty)
        'Authorization': 'Bearer $_customerToken',
    };
  }

  String _normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('998')) return '+$digits';
    return '+$digits';
  }

  Future<_ApiResult> _getJson(String path) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.adminBaseUrl}$path'),
        headers: _jsonHeaders(includeAuth: true),
      );
      return _parseApiResponse(response);
    } catch (_) {
      return _ApiResult(
        ok: false,
        statusCode: 0,
        error: _strings.connectionFailed,
      );
    }
  }

  Future<_ApiResult> _postJson(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.adminBaseUrl}$path'),
        headers: _jsonHeaders(includeAuth: true),
        body: jsonEncode(body),
      );
      return _parseApiResponse(response);
    } catch (_) {
      return _ApiResult(
        ok: false,
        statusCode: 0,
        error: _strings.connectionFailed,
      );
    }
  }

  Future<_ApiResult> _putJson(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppConfig.adminBaseUrl}$path'),
            headers: _jsonHeaders(includeAuth: true),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      return _parseApiResponse(response);
    } catch (_) {
      return _ApiResult(
        ok: false,
        statusCode: 0,
        error: _strings.connectionFailed,
      );
    }
  }

  Future<_ApiResult> _deleteRemote(
    String path, {
    Map<String, Object>? body,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.adminBaseUrl}$path'),
        body: body == null ? null : jsonEncode(body),
        headers: _jsonHeaders(includeAuth: true),
      );
      return _parseApiResponse(response);
    } catch (_) {
      return _ApiResult(
        ok: false,
        statusCode: 0,
        error: _strings.connectionFailed,
      );
    }
  }

  Future<_ApiResult> _deleteRemoteWithToken(String path, String token) async {
    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.adminBaseUrl}$path'),
        headers: {
          'Content-Type': 'application/json',
          if (AppConfig.mobileApiKey.isNotEmpty)
            'x-api-key': AppConfig.mobileApiKey,
          'Authorization': 'Bearer $token',
        },
      );
      return _parseApiResponse(response);
    } catch (_) {
      return _ApiResult(
        ok: false,
        statusCode: 0,
        error: _strings.connectionFailed,
      );
    }
  }

  bool _truthy(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1' || text == 'yes';
  }

  _ApiResult _parseApiResponse(http.Response response) {
    final body = utf8.decode(response.bodyBytes).trim();
    Map<String, dynamic> data = const <String, dynamic>{};
    if (body.isNotEmpty) {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return _ApiResult(
        ok: false,
        statusCode: response.statusCode,
        error: _strings.apiError(data['error'], status: response.statusCode),
        data: data,
      );
    }
    return _ApiResult(ok: true, statusCode: response.statusCode, data: data);
  }

  bool isFavorite(String productId) =>
      hasProduct(productId) && _favoriteProductIds.contains(productId);

  void toggleFavorite(String productId) {
    if (!hasProduct(productId)) return;
    if (_favoriteProductIds.contains(productId)) {
      _favoriteProductIds.remove(productId);
    } else {
      _favoriteProductIds.add(productId);
    }
    notifyListeners();
    _persistUserState();
  }

  int _catalogRequest = 0;
  Future<bool> loadRemoteCatalog({bool forceRefresh = false}) async {
    final request = ++_catalogRequest;
    final uri = Uri.parse('${AppConfig.adminBaseUrl}/api/public/catalog')
        .replace(
          queryParameters: forceRefresh
              ? {'refresh': DateTime.now().millisecondsSinceEpoch.toString()}
              : null,
        );
    try {
      final response = await http
          .get(
            uri,
            headers: {
              if (forceRefresh) 'Cache-Control': 'no-cache',
              if (forceRefresh) 'Pragma': 'no-cache',
              if (AppConfig.mobileApiKey.isNotEmpty)
                'x-api-key': AppConfig.mobileApiKey,
            },
          )
          .timeout(const Duration(seconds: 12));
      if (request != _catalogRequest ||
          response.statusCode < 200 ||
          response.statusCode >= 300) {
        return false;
      }
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (json['products'] is! List) return false;
      final settings = json['settings'] as Map<String, dynamic>?;
      _cafeName = (settings?['cafe_name'] as String?)?.trim().isNotEmpty == true
          ? settings!['cafe_name'] as String
          : 'Uzbur';
      _currency = (settings?['currency'] as String?)?.trim() ?? '';
      _deliveryFeeUzs = ((settings?['delivery_fee'] as num?) ?? 0).round();
      _minOrderUzs = ((settings?['min_order'] as num?) ?? 0).round();
      _venueAddress = (settings?['address'] as String?)?.trim() ?? '';
      _workHours = (settings?['work_hours'] as String?)?.trim() ?? '';
      _supportPhone = (settings?['support_phone'] as String?)?.trim() ?? '';
      _cardPaymentEnabled =
          ((settings?['card_payment_enabled'] as num?) ?? 1) == 1;
      _cashPaymentEnabled =
          ((settings?['cash_payment_enabled'] as num?) ?? 1) == 1;
      _cardPaymentText =
          (settings?['card_payment_text'] as String?)?.trim() ?? '';
      _splashImageUrl =
          (settings?['splash_image_url'] as String?)?.trim().isNotEmpty == true
          ? _resolveAdminUrl(settings!['splash_image_url'] as String)
          : _splashImageUrl;
      _splashTitleRu = (settings?['splash_title_ru'] as String?) ?? '';
      _splashTitleUz = (settings?['splash_title_uz'] as String?) ?? '';
      _splashSubtitleRu = (settings?['splash_subtitle_ru'] as String?) ?? '';
      _splashSubtitleUz = (settings?['splash_subtitle_uz'] as String?) ?? '';
      _splashShowOnce = ((settings?['splash_show_once'] as num?) ?? 1) == 1;

      _localizeCatalog(json);
      _verifiedCatalog = json;
      _catalogVerified = true;
      final previousSize = _cart.length;
      _cart.removeWhere((key, _) => !_validCartLine(key));
      if (_cart.length != previousSize) {
        // Persist removals so an item does not come back on its own after unhide.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefsCart, jsonEncode(_cart));
      }
      await _persistCatalogCache();
      return request == _catalogRequest;
    } catch (_) {
      return false;
    } finally {
      if (request == _catalogRequest) {
        _initialCatalogFailed = !_catalogVerified;
        notifyListeners();
      }
    }
  }

  // Reuse only this session's verified public response, never the unverified disk cache.
  Map<String, dynamic>? _verifiedCatalog;
  Map<String, Map<String, dynamic>> _productRows = const {};

  void _refreshLocalizedCatalog() {
    final data = _verifiedCatalog;
    if (data != null) _localizeCatalog(data);
  }

  void _localizeCatalog(Map<String, dynamic> json) {
    final lang = locale.languageCode;
    final categoriesRaw = (json['categories'] as List<dynamic>? ?? const []);
    final productsRaw = (json['products'] as List<dynamic>)
        .where((row) => row['is_active'] != 0 && row['is_active'] != false)
        .toList();
    final bannersRaw = (json['banners'] as List<dynamic>? ?? const []);

    _categories = categoriesRaw.map((item) {
      final map = item as Map<String, dynamic>;
      final title = _pickLocalized(map['name_ru'], map['name_uz'], lang);
      return Category(
        id: '${map['id']}',
        title: title,
        productCount: 0,
        imageUrl: _resolveAdminUrl(map['image_url'] as String?),
      );
    }).toList();

    _productRows = {
      for (final row in productsRaw)
        '${row['id']}': row as Map<String, dynamic>,
    };
    _products = productsRaw.map((row) => _readProduct(row, lang)).toList();

    final counts = <String, int>{};
    for (final product in _products) {
      counts.update(
        product.categoryId,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    // Фото категории по умолчанию — фото последнего добавленного товара категории.
    final latestImageByCategory = <String, String>{};
    final latestDateByCategory = <String, String>{};
    for (final item in productsRaw) {
      final map = item as Map<String, dynamic>;
      final categoryId = map['category_id']?.toString();
      final images = (map['images'] as List<dynamic>?) ?? const [];
      if (categoryId == null || images.isEmpty) continue;
      final url = images.first.toString();
      if (url.isEmpty) continue;
      final createdAt = map['created_at']?.toString() ?? '';
      final current = latestDateByCategory[categoryId];
      if (current == null || createdAt.compareTo(current) > 0) {
        latestDateByCategory[categoryId] = createdAt;
        latestImageByCategory[categoryId] = _resolveAdminUrl(url);
      }
    }

    _categories = _categories
        .map(
          (category) => Category(
            id: category.id,
            title: category.title,
            productCount: counts[category.id] ?? 0,
            imageUrl: category.imageUrl.isNotEmpty
                ? category.imageUrl
                : latestImageByCategory[category.id] ?? '',
          ),
        )
        .toList();

    _banners = bannersRaw.map((item) {
      final map = item as Map<String, dynamic>;
      return BannerItem(
        id: '${map['id']}',
        title: _pickLocalized(map['title_ru'], map['title_uz'], lang),
        imageUrl: _resolveAdminUrl(map['image_url'] as String?),
        bannerType: (map['banner_type'] as String?) ?? 'image',
        useTargetImage:
            map['use_target_image'] == 1 || map['use_target_image'] == true,
        targetProductId: map['target_product_id']?.toString(),
        targetCategoryId: map['target_category_id']?.toString(),
        targetProductIds: (map['target_product_ids']?.toString() ?? '')
            .split(',')
            .map((id) => id.trim())
            .where((id) => id.isNotEmpty)
            .toList(),
        linkUrl: map['link_url'] as String?,
      );
    }).toList();
    _availableProducts = {for (final p in _products) p.id: p};
  }

  Product _readProduct(Map<String, dynamic> map, String lang) {
    final description = _pickLocalized(
      map['description_text_ru'],
      map['description_text_uz'],
      lang,
    );
    final images = ((map['images'] as List<dynamic>?) ?? const [])
        .map((image) => image.toString())
        .where((url) => url.isNotEmpty)
        .map(_resolveAdminUrl)
        .toList();
    return Product(
      // iiko imports no physical stock (writes 0 on every new item).
      stock:
          map['synced_from_iiko'] == 1 &&
              map['stock'] == 0 &&
              map['stock_tracked'] != 1
          ? null
          : (map['stock'] as num?)?.toInt(),
      isPopular: _truthy(map['is_popular']),
      searchText: [
        map['title_uz'],
        map['title_ru'],
        map['sku'],
      ].whereType<String>().join(' '),
      id: '${map['id']}',
      categoryId: map['category_id'] == null ? '' : '${map['category_id']}',
      title: _pickLocalized(map['title_ru'], map['title_uz'], lang),
      description: description,
      priceUzs: _parseNum(map['price']).round(),
      rating: _parseNum(map['rating']).toDouble(),
      imageUrls: images,
      ingredients: _parseIngredients(
        _pickLocalized(map['ingredients_ru'], map['ingredients_uz'], lang),
      ),
      badge:
          _pickLocalized(map['badge_ru'], map['badge_uz'], lang).trim().isEmpty
          ? null
          : _pickLocalized(map['badge_ru'], map['badge_uz'], lang),
      portions: ((map['portionOptions'] as List<dynamic>?) ?? const []).map((
        raw,
      ) {
        final portion = raw as Map<String, dynamic>;
        return ProductPortion(
          id: '${portion['id']}',
          title: _pickLocalized(portion['label_ru'], portion['label_uz'], lang),
          priceUzs: _parseNum(portion['price']).round(),
        );
      }).toList(),
      modifierGroups: ((map['modifierGroups'] as List<dynamic>?) ?? const [])
          .map((raw) {
            final group = raw as Map<String, dynamic>;
            return ModifierGroup(
              id: '${group['id']}',
              title: _pickLocalized(group['name_ru'], group['name_uz'], lang),
              minQty: _parseNum(group['min_qty']).round(),
              // Товар с ценой 0: обязательная группа — это варианты товара,
              // выбрать можно только один.
              // Правила, заданные в админке вручную (например, пицца 50/50), не трогаем.
              maxQty:
                  group['manual_rules'] != true &&
                      _parseNum(map['price']).round() == 0 &&
                      _parseNum(group['min_qty']).round() >= 1
                  ? 1
                  : _parseNum(group['max_qty'] ?? 1).round(),
              freeQty: _parseNum(group['free_qty']).round(),
              isHidden: group['is_hidden'] == true,
              options: ((group['options'] as List<dynamic>?) ?? const []).map((
                rawOption,
              ) {
                final option = rawOption as Map<String, dynamic>;
                return ModifierOption(
                  id: '${option['id']}',
                  title: _pickLocalized(
                    option['name_ru'],
                    option['name_uz'],
                    lang,
                  ),
                  priceUzs: _parseNum(option['price']).round(),
                  maxQty: _parseNum(option['max_qty'] ?? 1).round(),
                  defaultQty: _parseNum(option['default_qty']).round(),
                  portionPrices: _parsePriceMap(option['portion_prices']),
                  autoTriggers:
                      ((option['auto_triggers'] as List<dynamic>?) ?? const [])
                          .map((item) => '$item')
                          .toList(),
                );
              }).toList(),
            );
          })
          .where((group) => group.options.isNotEmpty)
          .toList(),
    );
  }

  // Legacy orders carry only the Russian snapshot. Translate only an exact match, including
  // selected options. A renamed, hidden or removed item keeps its old title.
  String orderItemTitle(CustomerOrderItem item) {
    if (locale.languageCode == 'uz' && item.titleUz.isNotEmpty) {
      return item.titleUz;
    }
    if (locale.languageCode != 'uz' || item.requiresSelection) {
      return item.title;
    }
    final row = _productRows[item.productId];
    final current = _availableProducts[item.productId];
    if (row == null || current == null || !item.selection.isValidFor(current)) {
      return item.title;
    }
    String title(Product product) {
      final options = item.selection.describe(product);
      return options.isEmpty ? product.title : '${product.title} ($options)';
    }

    return item.title == title(_readProduct(row, 'ru'))
        ? title(current)
        : item.title;
  }

  String _pickLocalized(dynamic ru, dynamic uz, String lang) {
    final ruText = (ru as String?)?.trim() ?? '';
    final uzText = (uz as String?)?.trim() ?? '';
    if (lang == 'uz') {
      return uzText.isNotEmpty ? uzText : ruText;
    }
    return ruText.isNotEmpty ? ruText : uzText;
  }

  Map<String, int> _parsePriceMap(Object? raw) {
    if (raw is! Map) return const <String, int>{};
    return {
      for (final entry in raw.entries)
        '${entry.key}': _parseNum(entry.value).round(),
    };
  }

  List<String> _parseIngredients(String raw) {
    if (raw.trim().isEmpty) return const <String>[];
    return raw
        .split(RegExp(r'[,;\n]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  Future<void> initialize() async {
    await _restoreLocalState();
    await loadRemoteCatalog();
    await refreshCustomerAccount();
  }

  Future<void> _restoreLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_prefsLocale);
    if (localeCode != null && localeCode.isNotEmpty) {
      final saved = Locale(localeCode);
      if (AppLocalizations.delegate.isSupported(saved)) _locale = saved;
    }
    _authorized = prefs.getBool(_prefsAuthorized) ?? _authorized;
    _onboardingSeen = prefs.getBool(_prefsOnboardingSeen) ?? _onboardingSeen;
    _customerId = prefs.getInt(_prefsCustomerId);
    _customerToken = prefs.getString(_prefsCustomerToken) ?? _customerToken;
    _customerName = prefs.getString(_prefsCustomerName) ?? _customerName;
    _customerPhone = prefs.getString(_prefsCustomerPhone) ?? _customerPhone;
    _bonusBalance = prefs.getInt(_prefsBonusBalance) ?? _bonusBalance;

    final cartJson = prefs.getString(_prefsCart);
    if (cartJson != null) {
      final decoded = jsonDecode(cartJson);
      if (decoded is Map<String, dynamic>) {
        _cart
          ..clear()
          ..addAll(
            decoded.map((key, value) => MapEntry(key, (value as num).toInt())),
          );
      }
    }

    final favoritesJson = prefs.getString(_prefsFavorites);
    if (favoritesJson != null) {
      final decoded = jsonDecode(favoritesJson);
      if (decoded is List) {
        _favoriteProductIds
          ..clear()
          ..addAll(decoded.map((item) => item.toString()));
      }
    }

    final addressesJson = prefs.getString(_prefsAddresses);
    if (addressesJson != null) {
      final decoded = jsonDecode(addressesJson);
      if (decoded is List) {
        _addresses
          ..clear()
          ..addAll(
            decoded.map(
              (item) => _addressFromJson(item as Map<String, dynamic>),
            ),
          );
      }
    }

    final entries = prefs.getString(_prefsTransactions);
    if (entries != null) {
      _transactions
        ..clear()
        ..addAll(
          (jsonDecode(entries) as List).map(
            (e) => BonusTransaction.fromJson(e),
          ),
        );
    }
    final ordersJson = prefs.getString(_prefsOrders);
    if (ordersJson != null) {
      final decoded = jsonDecode(ordersJson);
      if (decoded is List) {
        _orders
          ..clear()
          ..addAll(
            decoded.map((item) => _orderFromJson(item as Map<String, dynamic>)),
          );
      }
    }

    final catalogJson = prefs.getString(_prefsCatalog);
    if (catalogJson != null) {
      final decoded = jsonDecode(catalogJson) as Map<String, dynamic>;
      final categoriesRaw = decoded['categories'] as List<dynamic>? ?? const [];
      final productsRaw = decoded['products'] as List<dynamic>? ?? const [];
      final bannersRaw = decoded['banners'] as List<dynamic>? ?? const [];
      final cafeName = decoded['cafeName'] as String?;
      final currency = decoded['currency'] as String?;
      final deliveryFeeUzs = decoded['deliveryFeeUzs'] as num?;
      final minOrderUzs = decoded['minOrderUzs'] as num?;
      final venueAddress = decoded['venueAddress'] as String?;
      final workHours = decoded['workHours'] as String?;
      final supportPhone = decoded['supportPhone'] as String?;
      final cardPaymentEnabled = decoded['cardPaymentEnabled'] as bool?;
      final cashPaymentEnabled = decoded['cashPaymentEnabled'] as bool?;
      final cardPaymentText = decoded['cardPaymentText'] as String?;
      final splashImageUrl = decoded['splashImageUrl'] as String?;
      final splashTitleRu = decoded['splashTitleRu'] as String?;
      final splashTitleUz = decoded['splashTitleUz'] as String?;
      final splashSubtitleRu = decoded['splashSubtitleRu'] as String?;
      final splashSubtitleUz = decoded['splashSubtitleUz'] as String?;
      final splashShowOnce = decoded['splashShowOnce'] as bool?;
      if (cafeName != null && cafeName.trim().isNotEmpty) {
        _cafeName = cafeName;
      }
      _currency = currency ?? _currency;
      _deliveryFeeUzs = deliveryFeeUzs?.toInt() ?? _deliveryFeeUzs;
      _minOrderUzs = minOrderUzs?.toInt() ?? _minOrderUzs;
      _venueAddress = venueAddress ?? _venueAddress;
      _workHours = workHours ?? _workHours;
      _supportPhone = supportPhone ?? _supportPhone;
      _cardPaymentEnabled = cardPaymentEnabled ?? _cardPaymentEnabled;
      _cashPaymentEnabled = cashPaymentEnabled ?? _cashPaymentEnabled;
      _cardPaymentText = cardPaymentText ?? _cardPaymentText;
      if (splashImageUrl != null && splashImageUrl.trim().isNotEmpty) {
        _splashImageUrl = splashImageUrl;
      }
      _splashTitleRu = splashTitleRu ?? _splashTitleRu;
      _splashTitleUz = splashTitleUz ?? _splashTitleUz;
      _splashSubtitleRu = splashSubtitleRu ?? _splashSubtitleRu;
      _splashSubtitleUz = splashSubtitleUz ?? _splashSubtitleUz;
      _splashShowOnce = splashShowOnce ?? _splashShowOnce;
      _categories = categoriesRaw
          .map((item) => _categoryFromJson(item as Map<String, dynamic>))
          .toList();
      _products = productsRaw
          .map((item) => _productFromJson(item as Map<String, dynamic>))
          .toList();
      _banners = bannersRaw
          .map((item) => _bannerFromJson(item as Map<String, dynamic>))
          .toList();
    }
    if (_authorized && _customerToken.isEmpty) {
      _setAuthorizedLocally(false);
    }
    notifyListeners();
  }

  Future<void> _persistUserState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsAuthorized, _authorized);
    if (_customerId != null) {
      await prefs.setInt(_prefsCustomerId, _customerId!);
    } else {
      await prefs.remove(_prefsCustomerId);
    }
    await prefs.setString(_prefsCustomerToken, _customerToken);
    await prefs.setString(_prefsCustomerName, _customerName);
    await prefs.setString(_prefsCustomerPhone, _customerPhone);
    await prefs.setInt(_prefsBonusBalance, _bonusBalance);
    await prefs.setString(_prefsCart, jsonEncode(_cart));
    await prefs.setString(
      _prefsFavorites,
      jsonEncode(_favoriteProductIds.toList()),
    );
    await prefs.setString(
      _prefsAddresses,
      jsonEncode(_addresses.map(_addressToJson).toList()),
    );
    await prefs.setString(
      _prefsTransactions,
      jsonEncode(_transactions.map((row) => row.toJson()).toList()),
    );
    await prefs.setString(
      _prefsOrders,
      jsonEncode(_orders.map(_orderToJson).toList()),
    );
    if (_locale != null) {
      await prefs.setString(_prefsLocale, _locale!.languageCode);
    } else if (prefs.containsKey(_prefsLocale)) {
      await prefs.remove(_prefsLocale);
    }
  }

  Future<void> _persistCatalogCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsCatalog,
      jsonEncode({
        'cafeName': _cafeName,
        'currency': _currency,
        'deliveryFeeUzs': _deliveryFeeUzs,
        'minOrderUzs': _minOrderUzs,
        'venueAddress': _venueAddress,
        'workHours': _workHours,
        'supportPhone': _supportPhone,
        'cardPaymentEnabled': _cardPaymentEnabled,
        'cashPaymentEnabled': _cashPaymentEnabled,
        'cardPaymentText': _cardPaymentText,
        'splashImageUrl': _splashImageUrl,
        'splashTitleRu': _splashTitleRu,
        'splashTitleUz': _splashTitleUz,
        'splashSubtitleRu': _splashSubtitleRu,
        'splashSubtitleUz': _splashSubtitleUz,
        'splashShowOnce': _splashShowOnce,
        'categories': _categories.map(_categoryToJson).toList(),
        'products': _products.map(_productToJson).toList(),
        'banners': _banners.map(_bannerToJson).toList(),
      }),
    );
  }

  Map<String, dynamic> _addressToJson(Address address) => {
    'id': address.id,
    'title': address.title,
    'addressLine': address.addressLine,
    'entrance': address.entrance,
    'floor': address.floor,
    'comment': address.comment,
    'isDefault': address.isDefault,
    'latitude': address.latitude,
    'longitude': address.longitude,
  };

  Address _addressFromJson(Map<String, dynamic> json) => Address(
    id: '${json['id']}',
    title: json['title'] as String? ?? '',
    addressLine:
        json['addressLine'] as String? ?? json['address_line'] as String? ?? '',
    entrance: json['entrance'] as String? ?? '',
    floor: json['floor'] as String? ?? '',
    comment: json['comment'] as String? ?? '',
    isDefault:
        json['isDefault'] as bool? ??
        (((json['is_default'] as num?) ?? 0).toInt() == 1),
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
  );

  Map<String, dynamic> _orderToJson(CustomerOrder order) => {
    'id': order.id,
    'createdAt': order.createdAt.toIso8601String(),
    'status': order.status,
    'orderType': order.orderType,
    'paymentStatus': order.paymentStatus,
    'addressTitle': order.addressTitle,
    'bonusEarned': order.bonusEarned,
    'totalAmountUzs': order.totalAmountUzs,
    'items': order.items
        .map(
          (item) => {
            'productId': item.productId,
            'title': item.title,
            'titleUz': item.titleUz,
            'priceUzs': item.priceUzs,
            'portionId': item.selection.portionId,
            'modifiers': [
              for (final e in item.selection.modifiers.entries)
                {'id': e.key, 'quantity': e.value},
            ],
            'requiresSelection': item.requiresSelection,
            'quantity': item.quantity,
          },
        )
        .toList(),
  };

  CustomerOrder _orderFromJson(Map<String, dynamic> json) => CustomerOrder(
    id: json['id']?.toString() ?? '',
    createdAt:
        DateTime.tryParse(
          json['createdAt'] as String? ?? json['created_at'] as String? ?? '',
        ) ??
        DateTime.now(),
    status: json['status'] == 'cancelled'
        ? 'canceled'
        : json['status'] as String? ?? 'new',
    orderType: json['orderType'] ?? 'delivery',
    paymentStatus: json['paymentStatus'] ?? '',
    addressTitle:
        json['addressTitle'] as String? ??
        json['addressText'] as String? ??
        json['address_text'] as String? ??
        '',
    bonusEarned:
        ((json['bonusEarned'] as num?) ?? (json['bonus_earned'] as num?) ?? 0)
            .toInt(),
    totalAmountUzs:
        ((json['totalAmountUzs'] as num?) ?? (json['total'] as num?))?.toInt(),
    items: ((json['items'] as List<dynamic>? ?? const [])).map((item) {
      final map = item as Map<String, dynamic>;
      return CustomerOrderItem(
        selection: CustomerOrderItem.selectionFrom(map),
        titleUz: map['titleUz']?.toString() ?? '',
        requiresSelection: map['requiresSelection'] == true,
        productId: map['productId']?.toString() ?? '${map['product_id'] ?? ''}',
        title: map['title'] as String? ?? '',
        priceUzs: _parseNum(map['priceUzs'] ?? map['price']).toInt(),
        quantity: _parseNum(map['quantity']).toInt(),
      );
    }).toList(),
  );

  Map<String, dynamic> _categoryToJson(Category category) => {
    'id': category.id,
    'title': category.title,
    'productCount': category.productCount,
    'imageUrl': category.imageUrl,
  };

  Category _categoryFromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    title: json['title'] as String,
    productCount: json['productCount'] as int? ?? 0,
    imageUrl: json['imageUrl'] as String? ?? '',
  );

  Map<String, dynamic> _productToJson(Product product) => {
    'id': product.id,
    'categoryId': product.categoryId,
    'stock': product.stock,
    'searchText': product.searchText,
    'title': product.title,
    'description': product.description,
    'priceUzs': product.priceUzs,
    'rating': product.rating,
    'imageUrls': product.imageUrls,
    'ingredients': product.ingredients,
    'badge': product.badge,
    'isPopular': product.isPopular,
    'portions': product.portions
        .map((p) => {'id': p.id, 'title': p.title, 'priceUzs': p.priceUzs})
        .toList(),
    'modifierGroups': product.modifierGroups
        .map(
          (g) => {
            'id': g.id,
            'title': g.title,
            'minQty': g.minQty,
            'maxQty': g.maxQty,
            'freeQty': g.freeQty,
            'isHidden': g.isHidden,
            'manualRules': true,
            'options': g.options
                .map(
                  (o) => {
                    'id': o.id,
                    'title': o.title,
                    'priceUzs': o.priceUzs,
                    'maxQty': o.maxQty,
                    'defaultQty': o.defaultQty,
                    'portionPrices': o.portionPrices,
                    'autoTriggers': o.autoTriggers,
                  },
                )
                .toList(),
          },
        )
        .toList(),
  };

  Product _productFromJson(Map<String, dynamic> json) => Product(
    stock: json['stock'] as int?,
    searchText: json['searchText'] ?? '',
    id: json['id'] as String,
    categoryId: json['categoryId'] as String? ?? '',
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    priceUzs: (json['priceUzs'] as num?)?.toInt() ?? 0,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    imageUrls: ((json['imageUrls'] as List<dynamic>? ?? const []))
        .map((item) => item.toString())
        .toList(),
    ingredients: ((json['ingredients'] as List<dynamic>? ?? const []))
        .map((item) => item.toString())
        .toList(),
    badge: json['badge'] as String?,
    isPopular: json['isPopular'] == true,
    portions: ((json['portions'] as List<dynamic>? ?? const [])).map((raw) {
      final p = raw as Map<String, dynamic>;
      return ProductPortion(
        id: '${p['id']}',
        title: p['title'] as String? ?? '',
        priceUzs: (p['priceUzs'] as num?)?.toInt() ?? 0,
      );
    }).toList(),
    modifierGroups: ((json['modifierGroups'] as List<dynamic>? ?? const []))
        .map((raw) {
          final g = raw as Map<String, dynamic>;
          return ModifierGroup(
            id: '${g['id']}',
            title: g['title'] as String? ?? '',
            minQty: (g['minQty'] as num?)?.toInt() ?? 0,
            // То же правило, что при загрузке с сервера: у товара с ценой 0
            // обязательная группа — варианты, выбирается только один.
            maxQty:
                g['manualRules'] != true &&
                    ((json['priceUzs'] as num?)?.toInt() ?? 0) == 0 &&
                    ((g['minQty'] as num?)?.toInt() ?? 0) >= 1
                ? 1
                : (g['maxQty'] as num?)?.toInt() ?? 1,
            freeQty: (g['freeQty'] as num?)?.toInt() ?? 0,
            isHidden: g['isHidden'] == true,
            options: ((g['options'] as List<dynamic>? ?? const [])).map((rawO) {
              final o = rawO as Map<String, dynamic>;
              return ModifierOption(
                id: '${o['id']}',
                title: o['title'] as String? ?? '',
                priceUzs: (o['priceUzs'] as num?)?.toInt() ?? 0,
                maxQty: (o['maxQty'] as num?)?.toInt() ?? 1,
                defaultQty: (o['defaultQty'] as num?)?.toInt() ?? 0,
                portionPrices: _parsePriceMap(o['portionPrices']),
                autoTriggers:
                    ((o['autoTriggers'] as List<dynamic>?) ?? const [])
                        .map((item) => '$item')
                        .toList(),
              );
            }).toList(),
          );
        })
        .toList(),
  );

  Map<String, dynamic> _bannerToJson(BannerItem banner) => {
    'id': banner.id,
    'title': banner.title,
    'imageUrl': banner.imageUrl,
    'bannerType': banner.bannerType,
    'useTargetImage': banner.useTargetImage,
    'targetProductId': banner.targetProductId,
    'targetCategoryId': banner.targetCategoryId,
    'targetProductIds': banner.targetProductIds,
    'linkUrl': banner.linkUrl,
  };

  BannerItem _bannerFromJson(Map<String, dynamic> json) => BannerItem(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    bannerType: json['bannerType'] as String? ?? 'image',
    useTargetImage: json['useTargetImage'] == true,
    targetProductId: json['targetProductId'] as String?,
    targetCategoryId: json['targetCategoryId'] as String?,
    targetProductIds: ((json['targetProductIds'] as List<dynamic>?) ?? const [])
        .map((id) => id.toString())
        .toList(),
    linkUrl: json['linkUrl'] as String?,
  );
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree.');
    return scope!.notifier!;
  }
}
