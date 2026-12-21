import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uzbur/src/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('first launch loads the catalog and remembers onboarding', () async {
    SharedPreferences.setMockInitialValues({});
    await http.runWithClient(
      () async {
        final first = AppState();
        await first.initialize();
        expect(first.shouldShowOnboarding, isTrue);
        expect(first.products.single.priceUzs, 25000);
        await first.markOnboardingSeen();
        first.dispose();

        final restarted = AppState();
        await restarted.initialize();
        expect(restarted.shouldShowOnboarding, isFalse);
        expect(restarted.authorized, isFalse);
        restarted.dispose();
      },
      () => MockClient((request) async {
        expect(request.url.path, '/api/public/catalog');
        return http.Response(
          jsonEncode({
            'settings': {'splash_show_once': 1},
            'products': [
              {'id': 1, 'title_uz': 'Sinov', 'price': 25000},
            ],
          }),
          200,
        );
      }),
    );
  });

  test(
    'startup restores both order outcomes and the credited balance',
    () async {
      SharedPreferences.setMockInitialValues({
        'user.authorized': true,
        'user.token': 'local-test',
      });
      final state = AppState();
      addTearDown(state.dispose);
      await http.runWithClient(
        state.initialize,
        () => MockClient((request) async {
          if (request.url.path == '/api/public/catalog') {
            return http.Response('{}', 200);
          }
          expect(request.url.path, '/api/public/account');
          return http.Response(
            jsonEncode({
              'account': {
                'customer': {
                  'id': 1,
                  'bonusBalance': 2500,
                  'totalSpent': 50000,
                  'totalOrders': 1,
                },
                'orders': [
                  {'id': 'second', 'status': 'canceled', 'total': 25000},
                  {'id': 'first', 'status': 'delivered', 'total': 50000},
                ],
              },
            }),
            200,
          );
        }),
      );
      expect(state.orders.map((order) => order.status), [
        'canceled',
        'delivered',
      ]);
      expect(state.orders.last.totalUzs, 50000);
      expect(state.bonusBalance, 2500);
    },
  );
}
