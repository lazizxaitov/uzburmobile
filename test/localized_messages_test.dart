import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uzbur/l10n/app_localizations.dart';
import 'package:uzbur/src/models/customer_order.dart';
import 'package:uzbur/src/screens/auth/login_screen.dart';
import 'package:uzbur/src/screens/onboarding/onboarding_screen.dart';
import 'package:uzbur/src/state/app_state.dart';
import 'package:uzbur/src/utils/api_messages.dart';

import 'screen_languages_test.dart'
    show localized, fixture, catalog, historyOrder, reply;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('The ARBs have matching keys, placeholders and scripts', () {
    Map<String, dynamic> messages(String lang) {
      final map =
          jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
              as Map<String, dynamic>;
      map.removeWhere((key, _) => key.startsWith('@'));
      return map;
    }

    final uz = messages('uz'), ru = messages('ru');
    expect(uz.keys.toSet(), ru.keys.toSet());
    Set<String> args(String value) =>
        RegExp(r'\{(\w+)(?:\}|,)').allMatches(value).map((m) => m[1]!).toSet();
    for (final key in uz.keys) {
      expect(args(uz[key]), args(ru[key]), reason: key);
      if (key == 'languageRussian' || key == 'languageUzbek') continue;
      expect(uz[key], isNot(matches(RegExp('[А-Яа-яЁё]'))), reason: key);
      final text = ru[key].toString().replaceAll(RegExp(r'\{\w+\}'), '');
      if (key != 'appTitle' && key != 'categoryProductCount') {
        expect(text, isNot(matches(RegExp('[a-z]{2,}'))), reason: key);
      }
    }
  });

  for (final lang in ['uz', 'ru']) {
    final uz = lang == 'uz';
    final l = lookupAppLocalizations(Locale(lang));
    Future<AppState> setup() async {
      SharedPreferences.setMockInitialValues({'app.locale': lang});
      final s = AppState();
      await http.runWithClient(s.initialize, () => MockClient(fixture));
      return s;
    }

    test(
      '$lang login uses translated known errors, network and opaque fallback',
      () async {
        final s = await setup();
        Future<String?> login(http.Client client) async =>
            (await http.runWithClient(
              () => s.loginCustomer(
                phone: '+998000000000',
                password: 'test-only',
              ),
              () => client,
            )).error;
        expect(
          await login(
            MockClient(
              (_) async => reply({'error': 'Неверный телефон или пароль'}, 401),
            ),
          ),
          uz
              ? 'Telefon raqami yoki parol noto‘g‘ri'
              : 'Неверный телефон или пароль',
        );
        expect(
          await login(
            MockClient(
              (_) async => reply({'error': 'unrecognized server message'}, 500),
            ),
          ),
          l.requestFailed,
        );
        expect(
          await login(
            MockClient((_) async => throw http.ClientException('network')),
          ),
          l.connectionFailed,
        );
        expect(s.authorized, isFalse);
      },
    );

    test(
      '$lang branch, checkout, account, card and SMS error translations',
      () {
        for (final row in {
          'Код недействителен или истек': l.smsExpired,
          'Неверный код': l.wrongCode,
          'Слишком много попыток': l.requestLimit,
          'Unauthorized': l.signInFirst,
          'Укажите имя, телефон и пароль': l.registrationRequired,
          'Укажите название и адрес': l.addressRequired,
          'Ваш адрес вне зоны доставки наших филиалов': l.outsideDelivery,
          'Филиал «425» сейчас закрыт (работает 09:00–22:00)':
              '${l.closedBranch("425")} · 09:00–22:00',
          'Минимальный заказ 30000': '${l.minOrder}: 30000 ${l.currencyUzs}',
          'Проверьте заказ в истории': l.checkHistory,
          'Один из товаров сейчас недоступен': l.cartMenuChanged,
          'Опция товара «Чай» больше недоступна, обновите корзину':
              l.menuOptionsChanged,
          'Некорректный номер карты': l.invalidCardNumber,
          'Ошибка подтверждения оплаты': l.paymentConfirmFailed,
        }.entries) {
          expect(l.apiError(row.key, status: 400), row.value);
        }
      },
    );

    test(
      '$lang history preserves renamed, hidden and annotated items',
      () async {
        final s = await setup();
        const original = 'Чай (Маленький, Лимон ×2)';
        const historical = CustomerOrderItem(
          productId: '1',
          title: 'Old 425',
          priceUzs: 11000,
          quantity: 2,
        );
        final current = CustomerOrderItem(
          productId: '1',
          title: original,
          priceUzs: 8000,
          quantity: 1,
          selection: CustomerOrderItem.selectionFrom(
            (historyOrder['items'] as List).single,
          ),
        );
        expect(
          s.orderItemTitle(current),
          uz ? 'Choy (Kichik, Limon ×2)' : original,
        );
        expect(s.orderItemTitle(historical), 'Old 425');
        expect(current.title, original);
        expect(current.priceUzs, 8000);
        await http.runWithClient(
          () => s.loadRemoteCatalog(),
          () => MockClient((_) async => reply({'products': []})),
        );
        expect(s.orderItemTitle(current), original);
      },
    );

    test('$lang localizes server prefixes, preserving free text', () {
      CustomerOrder order(String type, String address) => CustomerOrder(
        id: '425',
        createdAt: DateTime(2026),
        status: 'new',
        orderType: type,
        items: const [],
        addressTitle: address,
        bonusEarned: 0,
      );
      expect(
        order(
          'delivery',
          '425, Подъезд: 2, Этаж: 1, Комментарий: Test, Этаж: 3',
        ).location(l),
        '425, ${l.entrance}: 2, ${l.floor}: 1, ${l.comment}: Test, Этаж: 3',
      );
      expect(order('pickup', 'Самовывоз: 425').location(l), '${l.pickup}: 425');
      expect(
        order('dine_in', 'В ресторане: 425').location(l),
        '${l.atRestaurant}: 425',
      );
    });

    testWidgets('$lang missing onboarding copy falls back to this language', (
      t,
    ) async {
      t.view.physicalSize = const Size(480, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final s = await setup();
      final other = uz ? 'ru' : 'uz';
      await http.runWithClient(
        () => s.loadRemoteCatalog(),
        () => MockClient(
          (_) async => reply({
            ...catalog,
            'settings': {
              'splash_title_$other': 'untranslated',
              'splash_subtitle_$other': 'untranslated',
            },
          }),
        ),
      );
      await t.pumpWidget(localized(s, const OnboardingScreen()));
      await t.pumpAndSettle();
      expect(find.text(l.onboardingTitle), findsOneWidget);
      expect(find.text(l.onboardingSubtitle), findsOneWidget);
      expect(find.text('untranslated'), findsNothing);
    });

    testWidgets(
      '$lang switches in place with form errors and offline catalog',
      (t) async {
        final state = await setup();
        final next = Locale(uz ? 'ru' : 'uz');
        state.addToCart(state.products.single);
        await t.pumpWidget(localized(state, const LoginScreen()));
        await t.pumpAndSettle();
        await t.tap(find.byType(ElevatedButton).first);
        await t.pumpAndSettle();
        expect(find.text(l.passwordRequired), findsOneWidget);
        await http.runWithClient(() async {
          state.setLocale(next);
          await t.pumpAndSettle();
        }, () => MockClient((_) async => reply({}, 503)));
        expect(
          find.text(lookupAppLocalizations(next).passwordRequired),
          findsOneWidget,
        );
        expect(state.categories.single.title, uz ? 'Напитки' : 'Ichimliklar');
        expect(state.cartLines.single.product.title, uz ? 'Чай' : 'Choy');
        expect(
          state.cartLines.single.product.modifierGroups.single.title,
          uz ? 'Добавки' : 'Qo‘shimchalar',
        );
        expect(state.cartTotalUzs, 25000);
      },
    );
  }
}
