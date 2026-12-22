import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uzbur/src/models/branch.dart';
import 'package:uzbur/src/screens/catalog/product_screen.dart';
import 'package:uzbur/src/screens/menu/menu_screen.dart';
import 'package:uzbur/src/state/app_state.dart';

import 'checkout_test.dart' show app, catalog, ok, order, setup;

final hidden = {
  'products': [(catalog['products'] as List).last],
};
Future<bool> refresh(AppState state, Object data) => http.runWithClient(
  () => state.loadRemoteCatalog(forceRefresh: true),
  () => MockClient((request) async => ok(data)),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('category list refreshes on open and follows later hides', (
    t,
  ) async {
    final state = await setup();
    const first = {'id': 1, 'name_uz': 'Saboy paket'};
    const second = {'id': 2, 'name_uz': 'Dobavki fast food'};
    await refresh(state, {
      'categories': [first, second],
      'products': [],
    });
    var reads = 0;
    await http.runWithClient(
      () async {
        await t.pumpWidget(app(state, const MenuScreen()));
        await t.pumpAndSettle();
        expect(find.text('Saboy paket'), findsOneWidget);
        await t.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await t.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.text('Saboy paket'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('Dobavki fast food'),
          ),
          findsOneWidget,
        );
        expect(reads, 1);
        await refresh(state, {'categories': [], 'products': []});
        await t.pumpAndSettle();
        expect(find.text('Dobavki fast food'), findsNothing);
        expect(find.text('Hech narsa topilmadi'), findsOneWidget);
      },
      () => MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.queryParameters, contains('refresh'));
        reads++;
        return ok({
          'categories': [second],
          'products': [],
        });
      }),
    );
  });

  testWidgets(
    'category list fails visibly and retries with the current search',
    (t) async {
      final state = await setup();
      var reads = 0;
      await http.runWithClient(
        () async {
          await t.pumpWidget(app(state, const MenuScreen()));
          await t.enterText(find.byType(TextField), 'pizza');
          await t.pumpAndSettle();
          final list = find.byIcon(Icons.format_list_bulleted_rounded);
          await t.tap(list);
          await t.pumpAndSettle();
          expect(find.byType(BottomSheet), findsNothing);
          expect(
            find.text('Menyu yangilanmadi. Qayta urining.'),
            findsOneWidget,
          );
          await t.tap(list);
          await t.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          expect(find.text('Pizza'), findsWidgets);
          expect(find.text('Lavash'), findsNothing);
          expect(reads, 2);
        },
        () => MockClient((_) async {
          if (++reads == 1) return http.Response('', 503);
          return ok({
            'categories': [
              {'id': 1, 'name_uz': 'Lavash'},
              {'id': 2, 'name_uz': 'Pizza'},
            ],
            'products': [],
          });
        }),
      );
    },
  );

  testWidgets('an open product detail stops offering the hidden SKU', (
    t,
  ) async {
    final state = await setup();
    final old = state.products.first;
    await t.pumpWidget(app(state, ProductScreen(product: old)));
    await t.pumpAndSettle();
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(await refresh(state, hidden), isTrue);
    await t.pumpAndSettle();
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.text('Mahsulot hozir mavjud emas'), findsOneWidget);
    state.addToCart(old);
    expect(state.cartItemsCount, 0);
  });

  testWidgets(
    'search, saved IDs, cart badge and reorder follow visibility, history survives',
    (t) async {
      final state = await setup(
        prefs: {
          'user.orders': jsonEncode([order('old')]),
        },
      );
      final old = state.products.first;
      state.toggleFavorite(old.id);
      state.addToCart(old, qty: 2);
      await t.pumpWidget(app(state, const MenuScreen()));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'nabor');
      await t.pumpAndSettle();
      expect(find.text('Nabor salfetka'), findsOneWidget);
      expect(await refresh(state, hidden), isTrue);
      await t.pumpAndSettle();
      expect(find.text('Nabor salfetka'), findsNothing);
      expect(state.cartLines, isEmpty);
      expect(state.cartItemsCount, 0);
      expect(state.favoriteProductIds, isEmpty);
      expect(state.isFavorite(old.id), isFalse);
      expect(state.orders.single.items.last.title, 'Nabor');
      final result = await http.runWithClient(
        () => state.repeatOrder(state.orders.single),
        () => MockClient((r) async {
          expect(r.method, 'GET');
          return ok(hidden);
        }),
      );
      expect(result.ok, isFalse);
      expect(state.cart, isEmpty);
      final restarted = AppState();
      await http.runWithClient(
        restarted.initialize,
        () => MockClient((r) async => ok(catalog)),
      );
      expect(restarted.cart, isEmpty);
      expect(restarted.isFavorite(old.id), isTrue);
      expect(restarted.orders.single.id, 'old');
    },
  );

  test(
    'a stale mixed checkout refreshes before submit, never buys just the remainder',
    () async {
      final state = await setup();
      final original = state.products;
      var posts = 0;
      await http.runWithClient(
        () async {
          await state.loadBranches();
          state.setOrderType(OrderType.pickup);
          for (final p in original) {
            state.addToCart(p);
          }
          final result = await state.placeOrder(original);
          expect(posts, 0);
          expect(result.ok, isFalse);
          expect(state.cartItemsCount, 1);
          expect(state.cartLines.single.product.id, '2');
        },
        () => MockClient((r) async {
          if (r.url.path.endsWith('/branches')) {
            return ok({
              'items': [
                {'id': 1, 'name': 'Local'},
              ],
            });
          }
          if (r.method == 'POST') {
            posts++;
            return http.Response('', 400);
          }
          return ok(hidden);
        }),
      );
    },
  );

  test(
    'a previously refreshed mixed cart still requires fresh confirmation',
    () async {
      final state = await setup();
      final original = state.products;
      for (final p in original) {
        state.addToCart(p);
      }
      await refresh(state, hidden);
      expect(state.cartItemsCount, 1);
      await http.runWithClient(
        () async {
          final result = await state.placeOrder(original);
          expect(result.ok, isFalse);
          expect(result.error, contains('Savatni tekshiring'));
        },
        () => MockClient((r) async {
          expect(r.method, 'GET');
          return ok(hidden);
        }),
      );
    },
  );

  testWidgets('tapping search revalidates an open menu', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(393, 852);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final state = await setup();
    await refresh(state, {
      ...catalog,
      'categories': [
        {'id': 1, 'name_uz': 'Hide group', 'product_count': 2},
      ],
    });
    var requests = 0;
    await http.runWithClient(
      () async {
        await t.pumpWidget(app(state, const MenuScreen()));
        await t.pumpAndSettle();
        expect(state.products.length, 2);
        await t.tap(find.byType(TextField));
        await t.pumpAndSettle();
        expect(requests, 1);
        expect(state.products.single.id, '2');
      },
      () => MockClient((r) async {
        requests++;
        expect(r.method, 'GET');
        expect(r.url.path, '/api/public/catalog');
        return ok(hidden);
      }),
    );
  });

  test(
    'a removed portion cannot trap valid lines behind an invisible cart entry',
    () async {
      final state = await setup(
        prefs: {
          'user.cart': jsonEncode({'1': 1, '2|8|': 2}),
        },
      );
      expect(state.cartItemsCount, 1);
      expect(state.cart, {'1': 1});
      state.addCartLine('2|8|');
      expect(state.cartItemsCount, 1);
    },
  );

  test('a hidden item stops link and card requests before any POST', () async {
    final state = await setup();
    final original = state.products;
    for (final p in original) {
      state.addToCart(p);
    }
    await refresh(state, hidden);
    var posts = 0;
    await http.runWithClient(
      () async {
        final link = await state.placeLinkPaymentOrder(
          original,
          provider: 'click',
        );
        expect(link.ok, isFalse);
        final start = await state.startPlumPayment(
          products: original,
          amountUzs: state.cartTotalUzs,
          cardNumber: '',
          expireDate: '',
        );
        expect(start.ok, isFalse);
        final confirm = await state.confirmPlumPaymentAndPlaceOrder(
          products: original,
          session: 1,
          otp: '',
        );
        expect(confirm.ok, isFalse);
        expect(state.cartItemsCount, 1);
      },
      () => MockClient((r) async {
        if (r.method != 'GET') posts++;
        return ok(hidden);
      }),
    );
    expect(posts, 0);
  });

  test('an offline cold start cannot offer an unverified saved SKU', () async {
    final first = await setup();
    first.addToCart(first.products.first);
    await refresh(first, catalog);
    final restarted = AppState();
    await http.runWithClient(
      restarted.initialize,
      () => MockClient((r) async => http.Response('', 503)),
    );
    expect(restarted.products, isEmpty);
    expect(restarted.cartLines, isEmpty);
    expect(restarted.cartItemsCount, 0);
    expect(await refresh(restarted, hidden), isTrue);
    expect(restarted.cart, isEmpty);
  });
}
