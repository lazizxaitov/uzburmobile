import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uzbur/src/models/cart_selection.dart';
import 'package:uzbur/src/widgets/cart_quantity_control.dart';
import 'package:uzbur/src/screens/profile/profile_screen.dart';
import 'checkout_test.dart' show setup, app, ok, catalog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'stock covers the sum of different portions and restored lines',
    () async {
      final s = await setup();
      final sku = s.products.last;
      s.addToCart(sku, qty: 3, selection: const CartSelection(portionId: '1'));
      s.addToCart(sku, qty: 2, selection: const CartSelection(portionId: '2'));
      expect(s.cartQuantityOf(sku.id), 3);
      s.addToCart(sku, selection: const CartSelection(portionId: '2'));
      expect(s.cartQuantityOf(sku.id), 4);
      s.addCartLine(s.cartLines.last.key);
      expect(s.cartItemsCount, 4);
    },
  );

  testWidgets('catalog plus stops at stock and explains why', (t) async {
    final s = await setup();
    final sku = s.products.first;
    s.addToCart(sku, qty: 2);
    await t.pumpWidget(
      app(
        s,
        Scaffold(
          body: CartQuantityControl(product: sku, state: s),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.add_rounded));
    await t.pumpAndSettle();
    expect(s.cartItemsCount, 2);
    expect(find.textContaining('yetarli emas'), findsOneWidget);
  });

  test(
    'stock falling during checkout blocks the whole order before POST',
    () async {
      final s = await setup();
      s.addToCart(s.products.first, qty: 2);
      var posts = 0;
      await http.runWithClient(
        () async {
          final result = await s.placeOrder(s.products);
          expect(result.ok, false);
          expect(result.error, contains('yetarli emas'));
          expect(s.cartItemsCount, 2);
          expect(posts, 0);
        },
        () => MockClient((r) async {
          if (r.method == 'POST') posts++;
          return ok({
            ...catalog,
            'products': [
              {
                'id': 1,
                'title_uz': 'Nabor salfetka',
                'stock': 1,
                'price': 1000,
              },
              (catalog['products'] as List).last,
            ],
          });
        }),
      );
    },
  );

  test('unexpected auth token never calls account deletion', () async {
    final s = await setup();
    final calls = <String>[];
    await http.runWithClient(
      () async {
        final result = await s.registerCustomer(
          name: 'Test',
          phone: '+998000000001',
          password: 'demo',
        );
        expect(result.ok, false);
        expect(s.authorized, false);
      },
      () => MockClient((r) async {
        calls.add('${r.method} ${r.url.path}');
        return ok({'token': 'unexpected'});
      }),
    );
    expect(calls, isNot(contains('DELETE /api/public/account')));
  });

  testWidgets(
    'account deletion requires confirmation and explicit server acknowledgement',
    (t) async {
      final s = await setup();
      final calls = <http.Request>[];
      await http.runWithClient(
        () async {
          await s.loginCustomer(phone: '+998000000001', password: 'demo');
          expect(s.authorized, true);
          await t.pumpWidget(app(s, const ProfileScreen()));
          await t.pumpAndSettle();
          Future<void> press(String text) async {
            final f = find.text(text);
            if (f.evaluate().isEmpty) {
              await t.drag(find.byType(ListView).last, const Offset(0, -450));
              await t.pumpAndSettle();
            }
            await t.ensureVisible(f);
            await t.pumpAndSettle();
            await t.tap(f);
            await t.pumpAndSettle();
          }

          await press('Akkauntni o‘chirish');
          await press('Bekor qilish');
          expect(calls, isEmpty);
          await press('Akkauntni o‘chirish');
          await press('O‘chirish');
          expect(s.authorized, true);
          expect(jsonDecode(calls.single.body), {'confirmDeletion': true});
          expect(calls.single.headers['Authorization'], 'Bearer demo-token');
          await press('Akkauntni o‘chirish');
          await press('O‘chirish');
          expect(s.authorized, false);
          expect(s.customerToken, isEmpty);
          expect(calls.length, 2);
        },
        () => MockClient((r) async {
          if (r.method == 'DELETE') {
            calls.add(r);
            return ok({'ok': true, if (calls.length > 1) 'deleted': true});
          }
          return ok({
            'token': 'demo-token',
            'account': {
              'customer': {
                'id': 1,
                'fullName': 'Synthetic',
                'phone': '+998000000001',
              },
            },
          });
        }),
      );
    },
  );
}
