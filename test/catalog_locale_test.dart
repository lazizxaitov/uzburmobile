import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uzbur/l10n/app_localizations.dart';
import 'package:uzbur/src/models/branch.dart';
import 'package:uzbur/src/screens/cart/cart_screen.dart';
import 'package:uzbur/src/screens/menu/menu_screen.dart';
import 'package:uzbur/src/state/app_state.dart';

import 'checkout_test.dart' show ok;

class _Fixture {
  int count = 1;
  int posts = 0;
  bool offline = false;

  Future<http.Response> request(http.Request request) async {
    if (request.method != 'GET') {
      posts++;
      return http.Response('', 400);
    }
    if (request.url.path.endsWith('/branches')) {
      return ok({
        'items': [
          {'id': 1, 'name': 'Local'},
        ],
      });
    }
    if (offline) return http.Response('', 503);
    return ok({
      'categories': [
        {'id': 1, 'name_ru': 'Бургер', 'name_uz': 'Burger'},
      ],
      'products': [
        for (var id = 1; id <= count; id++)
          {
            'id': id,
            'category_id': 1,
            'title_ru': 'Atlas',
            'title_uz': 'Atlas',
            'price': 25000,
            'stock': 9,
          },
      ],
    });
  }
}

void main() {
  for (final scenario in [
    (device: ['ru'], app: 'uz', expected: 'uz'),
    (device: ['uz'], app: 'ru', expected: 'ru'),
    (device: ['en', 'uz'], app: '', expected: 'uz'),
    (device: ['en', 'ru'], app: '', expected: 'ru'),
  ]) {
    final uz = scenario.expected == 'uz';
    final name =
        'device ${scenario.device}, app ${scenario.app.isEmpty ? "auto" : scenario.app}';
    Future<void> run(
      WidgetTester t,
      Future<void> Function(AppState, _Fixture) body,
    ) async {
      final platform = t.binding.platformDispatcher;
      platform.localesTestValue = scenario.device
          .map((code) => Locale(code))
          .toList();
      addTearDown(platform.clearLocalesTestValue);
      SharedPreferences.setMockInitialValues({
        if (scenario.app.isNotEmpty) 'app.locale': scenario.app,
      });
      final fixture = _Fixture();
      await http.runWithClient(() async {
        final state = AppState();
        await state.initialize();
        await body(state, fixture);
        expect(fixture.posts, 0);
      }, () => MockClient(fixture.request));
    }

    Widget app(AppState state, Widget screen) => AppStateScope(
      appState: state,
      child: MaterialApp(
        locale: state.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: screen,
      ),
    );

    testWidgets(
      '$name — blocked checkout uses the screen language and sends no POST',
      (t) => run(t, (s, f) async {
        await s.loadBranches();
        s.setOrderType(OrderType.pickup);
        s.addToCart(s.products.single);
        await t.pumpWidget(app(s, const CartScreen()));
        await t.pumpAndSettle();
        f.count = 0;
        await t.tap(
          find.text(uz ? 'Buyurtmani rasmiylashtirish' : 'Оформить заказ'),
        );
        await t.pumpAndSettle();
        expect(f.posts, 0);
        expect(s.cartItemsCount, 0);
        expect(
          find.text(uz ? 'Savat bo‘sh' : 'Корзина пустая'),
          findsOneWidget,
        );
        expect(
          find.text(
            uz
                ? 'Menyu o‘zgardi. Savatni tekshiring.'
                : 'Меню изменилось. Проверьте корзину.',
          ),
          findsOneWidget,
        );
      }),
    );

    testWidgets(
      '$name — refresh failure keeps the basket and does not submit',
      (t) => run(t, (s, f) async {
        s.addToCart(s.products.single);
        f.offline = true;
        final result = await s.placeOrder(s.products);
        expect(result.ok, isFalse);
        expect(
          result.error,
          uz
              ? 'Menyu yangilanmadi. Qayta urining.'
              : 'Меню не обновлено. Повторите попытку.',
        );
        expect(s.cartItemsCount, 1);
      }),
    );

    testWidgets(
      '$name — counts of visible products, including Russian teens',
      (t) => run(t, (s, f) async {
        await t.pumpWidget(app(s, const MenuScreen()));
        await t.pumpAndSettle();
        expect(find.text(uz ? 'Burger' : 'Бургер'), findsOneWidget);
        for (final entry in const {
          1: 'позиция',
          2: 'позиции',
          4: 'позиции',
          5: 'позиций',
          11: 'позиций',
          12: 'позиций',
          14: 'позиций',
          21: 'позиция',
          22: 'позиции',
          25: 'позиций',
          111: 'позиций',
        }.entries) {
          f.count = entry.key;
          expect(await s.loadRemoteCatalog(forceRefresh: true), isTrue);
          await t.pumpAndSettle();
          expect(
            find.text('${entry.key} ${uz ? "ta mahsulot" : entry.value}'),
            findsOneWidget,
          );
        }
        f.count = 0;
        await s.loadRemoteCatalog(forceRefresh: true);
        await t.pumpAndSettle();
        expect(find.textContaining(RegExp('ta mahsulot|позици')), findsNothing);
      }),
    );
  }
}
