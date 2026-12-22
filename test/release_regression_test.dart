import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uzbur/src/models/customer_order.dart';
import 'package:uzbur/src/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uzbur/src/models/product.dart';
import 'package:uzbur/src/screens/auth/register_screen.dart';
import 'package:uzbur/src/screens/cart/fulfillment_section.dart';
import 'package:uzbur/src/screens/catalog/category_screen.dart';
import 'package:uzbur/src/screens/menu/menu_screen.dart';
import 'package:uzbur/src/screens/home/home_screen.dart';
import 'checkout_test.dart' show app, setup, ok, catalog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('empty branches can be retried without a map', (t) async {
    final state = await setup();
    var calls = 0;
    await t.pumpWidget(
      app(
        state,
        Scaffold(
          body: BranchPicker(
            branches: const [],
            selectedId: null,
            loading: false,
            onSelected: (_) => fail('no branches'),
            onRetry: () => calls++,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Qayta urinish'));
    expect(calls, 1);
  });
  test(
    'list price respects capacity, free units and size-dependent prices',
    () {
      const p = Product(
        id: '1',
        categoryId: '1',
        title: 'Kit',
        description: '',
        priceUzs: 1000,
        rating: 0,
        imageUrls: [],
        portions: [
          ProductPortion(id: 's', title: 'S', priceUzs: 1000),
          ProductPortion(id: 'l', title: 'L', priceUzs: 1200),
        ],
        modifierGroups: [
          ModifierGroup(
            id: '1',
            title: 'Sauce',
            minQty: 2,
            maxQty: 3,
            freeQty: 1,
            options: [
              ModifierOption(
                id: 'x',
                title: 'A',
                priceUzs: 900,
                maxQty: 2,
                defaultQty: 0,
                portionPrices: {'l': 100},
              ),
              ModifierOption(
                id: 'y',
                title: 'B',
                priceUzs: 250,
                maxQty: 1,
                defaultQty: 0,
              ),
            ],
          ),
        ],
      );
      expect(p.displayPriceUzs, 1300);
    },
  );
  test('order item title survives missing SKU and changed options', () async {
    final state = await setup();
    const item = CustomerOrderItem(
      productId: '',
      title: 'Набор (Соус)',
      titleUz: 'Nabor (Sous)',
      priceUzs: 1000,
      quantity: 1,
      requiresSelection: true,
    );
    expect(state.orderItemTitle(item), 'Nabor (Sous)');
    await http.runWithClient(() async {
      state.setLocale(const Locale('ru'));
      expect(state.orderItemTitle(item), 'Набор (Соус)');
    }, () => MockClient((_) async => ok(catalog)));
  });
  testWidgets('invalid registration stays in form with no POST', (t) async {
    final state = await setup();
    var calls = 0;
    await http.runWithClient(
      () async {
        await t.pumpWidget(app(state, const RegisterScreen()));
        await t.tap(find.byType(ElevatedButton));
        await t.pumpAndSettle();
        expect(find.text('Ismingizni kiriting'), findsOneWidget);
        expect(find.text('Telefon raqamini to‘liq kiriting'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(
          (await state.registerCustomer(
            name: 'A',
            phone: '+998000000111',
            password: '123',
          )).ok,
          isFalse,
        );
        expect(calls, 0);
      },
      () => MockClient((_) async {
        calls++;
        return ok({});
      }),
    );
  });
  testWidgets('popular chip and sheet filter by flag, not words in name', (
    t,
  ) async {
    final state = await setup();
    await http.runWithClient(
      () async {
        await state.loadRemoteCatalog(forceRefresh: true);
      },
      () => MockClient(
        (_) async => ok({
          'categories': [
            {'id': 1, 'name_uz': 'Test'},
          ],
          'products': [
            for (final i in [0, 1])
              {
                'id': i + 1,
                'category_id': 1,
                'title_uz': 'Kombo $i',
                'price': 25000,
                'is_popular': i,
                'stock': 3,
              },
          ],
        }),
      ),
    );
    await t.binding.setSurfaceSize(const Size(402, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(state, const HomeScreen()));
    await t.pumpAndSettle();
    final grid = find.byType(GridView);
    expect(
      find.descendant(of: grid, matching: find.text('Kombo 0')),
      findsNothing,
    );
    expect(
      find.descendant(of: grid, matching: find.text('Kombo 1')),
      findsOneWidget,
    );
    await t.pumpWidget(
      app(state, CategoryScreen(category: state.categories.single)),
    );
    await t.pumpAndSettle();
    expect(find.text('Kombo 0'), findsOneWidget);
    await t.tap(find.text('Ommabop'));
    await t.pumpAndSettle();
    expect(find.text('Kombo 0'), findsNothing);
    expect(find.text('Kombo 1'), findsOneWidget);
    await t.tap(find.byIcon(Icons.tune_rounded));
    await t.pumpAndSettle();
    await t.tap(find.text('Barchasi').last);
    await t.pumpAndSettle();
    expect(find.text('Kombo 0'), findsOneWidget);
  });
  for (final screen in [const HomeScreen(), const MenuScreen()]) {
    testWidgets('${screen.runtimeType} recovers after an offline launch', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({'app.locale': 'uz'});
      final state = AppState();
      var online = false;
      var retries = 0;
      await http.runWithClient(
        () async {
          await state.initialize();
          await t.pumpWidget(app(state, screen));
          await t.pumpAndSettle();
          expect(
            find.text('Menyu yangilanmadi. Qayta urining.'),
            findsOneWidget,
          );
          expect(state.products, isEmpty);
          online = true;
          await t.tap(find.text('Qayta urinish'));
          await t.pumpAndSettle();
          expect(retries, 1);
          expect(state.products, isNotEmpty);
          expect(find.text('Qayta urinish'), findsNothing);
        },
        () => MockClient((request) async {
          if (!online) return http.Response('', 503);
          retries++;
          return ok(catalog);
        }),
      );
    });
    testWidgets('${screen.runtimeType} explains and clears a miss', (t) async {
      final state = await setup();
      await t.pumpWidget(app(state, screen));
      await t.enterText(find.byType(TextField), 'not-in-catalog');
      await t.pumpAndSettle();
      expect(find.text('Hech narsa topilmadi'), findsOneWidget);
      await t.tap(find.byTooltip('Qidiruvni tozalash'));
      await t.pumpAndSettle();
      expect(find.text('Hech narsa topilmadi'), findsNothing);
      expect(t.widget<TextField>(find.byType(TextField)).controller!.text, '');
    });
  }
}
