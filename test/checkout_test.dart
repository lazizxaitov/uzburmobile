import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uzbur/l10n/app_localizations.dart';
import 'package:uzbur/src/config/app_config.dart';
import 'package:uzbur/src/state/app_state.dart';
import 'package:uzbur/src/screens/catalog/product_screen.dart';
import 'package:uzbur/src/screens/orders/orders_screen.dart';
import 'package:uzbur/src/screens/auth/login_screen.dart';
import 'package:uzbur/src/screens/menu/menu_screen.dart';
import 'package:uzbur/src/screens/profile/bonuses_screen.dart';
import 'package:uzbur/src/routing/app_router.dart';
import 'package:uzbur/src/models/branch.dart';
import 'package:uzbur/src/models/customer_order.dart';

const catalog = {
  'settings': {'delivery_fee': 4000},
  'products': [
    {
      'id': 1,
      'title_ru': 'Приборы и салфетки',
      'title_uz': 'Nabor salfetka',
      'stock': 2,
      'price': 1000,
    },
    {
      'id': 2,
      'title_ru': 'Audit Combo',
      'stock': 4,
      'price': 5000,
      'portionOptions': [
        {'id': 1, 'price': 5000},
        {'id': 2, 'price': 10000},
      ],
    },
  ],
};
http.Response ok(Object value) => http.Response.bytes(
  utf8.encode(jsonEncode(value)),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
Widget app(AppState s, Widget home) => AppStateScope(
  appState: s,
  child: MaterialApp(
    locale: const Locale('uz'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
    routes: {AppRoutes.cart: (_) => const Scaffold(body: Text('CART'))},
  ),
);
Map<String, Object> order(String id, {int portion = 2}) => {
  'id': id,
  'status': 'delivered',
  'orderType': 'pickup',
  'items': [
    {
      'productId': '2',
      'quantity': 1,
      'title': 'Combo',
      'portionId': portion,
      'price': 1,
    },
    {'productId': '1', 'quantity': 2, 'title': 'Nabor'},
  ],
};
Future<AppState> setup({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues({'app.locale': 'uz', ...prefs});
  final s = AppState();
  await http.runWithClient(
    s.initialize,
    () => MockClient((r) async => ok(catalog)),
  );
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('same calendar as the Tashkent sales report', () {
    expect(tashkentDate(DateTime.utc(2026, 12, 20, 18, 59)), '20.12.2026');
    expect(tashkentDate(DateTime.utc(2026, 12, 20, 19)), '21.12.2026');
  });
  test('local origin cannot fall back or redirect to production', () {
    expect(AppConfig.local, isTrue);
    expect(AppConfig.localOrigin(''), 'http://127.0.0.1:9');
    expect(Uri.parse(AppConfig.adminBaseUrl).host, '127.0.0.1');
    for (final value in [
      'https://example.invalid',
      'http://127.0.0.1:1@other.invalid',
      'http://127.0.0.1:12/path',
      'http://127.0.0.1',
      'http://127.0.0.1:0',
    ]) {
      expect(() => AppConfig.localOrigin(value), throwsA(isA<StateError>()));
    }
  });
  testWidgets('invalid login shows both UZ field errors and makes no request', (
    t,
  ) async {
    final s = await setup();
    var hits = 0;
    await http.runWithClient(
      () async {
        await t.pumpWidget(app(s, const LoginScreen()));
        await t.pumpAndSettle();
        await t.tap(find.byType(ElevatedButton).first);
        await t.pumpAndSettle();
        expect(find.text('Telefon raqamini to‘liq kiriting'), findsOneWidget);
        expect(find.text('Parolni kiriting'), findsOneWidget);
        expect(
          (await s.loginCustomer(phone: '+998 00', password: 'abc')).ok,
          isFalse,
        );
        expect(
          (await s.loginCustomer(phone: '+998000000000', password: ' ')).ok,
          isFalse,
        );
      },
      () => MockClient((r) async {
        hits++;
        return ok({});
      }),
    );
    expect(hits, 0);
  });
  testWidgets(
    'menu finds products in both languages independently of category',
    (t) async {
      final s = await setup();
      await t.pumpWidget(app(s, const MenuScreen()));
      await t.pumpAndSettle();
      for (final term in ['nabor', 'САЛФЕТКИ', 'aud']) {
        await t.enterText(find.byType(TextField), term);
        await t.pumpAndSettle();
        expect(
          find.text(term == 'aud' ? 'Audit Combo' : 'Nabor salfetka'),
          findsOneWidget,
        );
      }
    },
  );
  testWidgets(
    'optional accessory 0/1/2, switch fulfillment, restore and remove',
    (t) async {
      final s = await setup();
      expect(s.cartItemsCount, 0);
      await t.pumpWidget(app(s, ProductScreen(product: s.products.first)));
      await t.pumpAndSettle();
      await t.tap(find.byType(ElevatedButton).last);
      await t.pumpAndSettle();
      expect(s.cartItemsCount, 1);
      expect(s.cartSubtotalUzs, 1000);
      expect(s.cartTotalUzs, 5000);
      s.addToCart(s.products.first);
      for (final type in OrderType.values) {
        s.setOrderType(type);
        expect(s.cartSubtotalUzs, 2000);
      }
      await t.pumpAndSettle();
      final restored = AppState();
      await http.runWithClient(
        restored.initialize,
        () => MockClient((r) async => ok(catalog)),
      );
      expect(restored.cartItemsCount, 2);
      restored.removeFromCart(restored.products.first, qty: 2);
      expect(restored.cartSubtotalUzs, 0);
      expect(restored.cartTotalUzs, 0);
    },
  );
  testWidgets(
    'repeat failure, retry, two taps, fresh portion price and no POST',
    (t) async {
      final s = await setup(
        prefs: {
          'user.orders': jsonEncode([order('R')]),
        },
      );
      var hits = 0;
      await http.runWithClient(
        () async {
          await t.pumpWidget(app(s, const OrdersScreen()));
          await t.pumpAndSettle();
          final repeat = find.byIcon(Icons.replay_rounded);
          await t.tap(repeat);
          await t.pump();
          expect(s.cartItemsCount, 0);
          expect(find.textContaining('Menyu yangilanmadi'), findsOneWidget);
          await t.tap(repeat);
          await t.tap(repeat);
          await t.pumpAndSettle();
          expect(find.text('CART'), findsOneWidget);
          expect(s.cartItemsCount, 3);
          expect(s.cartSubtotalUzs, 12000);
          await t.pumpWidget(const SizedBox.shrink());
        },
        () => MockClient((r) async {
          expect(r.method, 'GET');
          expect(r.url.path, '/api/public/catalog');
          return ++hits == 1 ? http.Response('', 503) : ok(catalog);
        }),
      );
      expect(hits, 2);
    },
  );
  test('missing portion and low stock never insert partial lines', () async {
    final s = await setup(
      prefs: {
        'user.orders': jsonEncode([order('A', portion: 9), order('B')]),
      },
    );
    s.addToCart(s.products.first);
    await http.runWithClient(() async {
      for (final o in s.orders) {
        expect((await s.repeatOrder(o)).ok, isFalse);
        expect(s.cartItemsCount, 1);
      }
    }, () => MockClient((r) async => ok(catalog)));
  });
  testWidgets('bonus history reads only the transaction ledger after restart', (
    t,
  ) async {
    final s = await setup(
      prefs: {
        'user.bonus_transactions': jsonEncode([
          {
            'id': 1,
            'externalId': 'R1',
            'amount': 2500,
            'type': 'earned',
            'createdAt': '2026-12-21T00:00:00Z',
          },
        ]),
        'user.orders': jsonEncode([
          order('R1'),
          {...order('R2'), 'status': 'cancelled', 'bonusEarned': 1250},
        ]),
      },
    );
    expect(s.orders.last.status, 'canceled');
    expect(s.earnedFor('R2'), 0);
    await t.pumpWidget(app(s, const BonusesScreen()));
    await t.pumpAndSettle();
    expect(find.text('+2500'), findsOneWidget);
    expect(find.text('+1250'), findsNothing);
  });
  test(
    'older catalog response arriving last cannot revert a new title or photo',
    () async {
      final s = await setup();
      final wait = Completer<http.Response>();
      var count = 0;
      await http.runWithClient(
        () async {
          final old = s.loadRemoteCatalog();
          expect(await s.loadRemoteCatalog(), true);
          wait.complete(ok(catalog));
          expect(await old, false);
          expect(s.products.single.title, 'New');
          expect(s.products.single.primaryImageUrl, endsWith('blue.png'));
        },
        () => MockClient(
          (r) async => ++count == 1
              ? wait.future
              : ok({
                  'products': [
                    {
                      'id': 1,
                      'title_uz': 'New',
                      'images': ['/uploads/blue.png'],
                    },
                  ],
                }),
        ),
      );
    },
  );
  test(
    'cash double submit shares one request, lost response retries the same key',
    () async {
      final s = await setup();
      final keys = <String?>[];
      await http.runWithClient(
        () async {
          await s.loadBranches();
          s.setOrderType(OrderType.dineIn);
          s.addToCart(s.products.first, qty: 2);
          final pair = await Future.wait([
            s.placeOrder(s.products),
            s.placeOrder(s.products),
          ]);
          expect(pair.every((r) => !r.ok), true);
          expect(keys.length, 1);
          expect((await s.placeOrder(s.products)).ok, true);
          expect(keys.last, isNotNull);
          expect(keys.first, keys.last);
          expect(s.cartItemsCount, 0);
        },
        () => MockClient((r) async {
          if (r.url.path.endsWith('branches')) {
            return ok({
              'items': [
                {'id': 1, 'name': 'Test'},
              ],
            });
          }
          if (r.url.path.endsWith('/catalog')) {
            if (keys.isEmpty) return ok(catalog);
            // The server already sold the last two units before the response was lost.
            return ok({
              ...catalog,
              'products': [
                {...(catalog['products'] as List).first as Map, 'stock': 0},
                (catalog['products'] as List).last,
              ],
            });
          }
          keys.add(r.headers['Idempotency-Key']);
          expect(jsonDecode(r.body)['items'].single['quantity'], 2);
          if (keys.length == 1) throw http.ClientException('offline');
          return ok({
            'order': {
              'externalId': 'R',
              'total': 2000,
              'orderType': 'dine_in',
              'items': [],
            },
          });
        }),
      );
    },
  );
}
