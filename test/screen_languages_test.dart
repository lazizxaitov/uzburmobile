import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uzbur/l10n/app_localizations.dart';
import 'package:uzbur/src/models/branch.dart';
import 'package:uzbur/src/screens/auth/login_screen.dart';
import 'package:uzbur/src/screens/auth/register_screen.dart';
import 'package:uzbur/src/screens/cart/cart_screen.dart';
import 'package:uzbur/src/screens/catalog/category_screen.dart';
import 'package:uzbur/src/screens/catalog/product_screen.dart';
import 'package:uzbur/src/screens/home/home_screen.dart';
import 'package:uzbur/src/screens/menu/menu_screen.dart';
import 'package:uzbur/src/screens/onboarding/onboarding_screen.dart';
import 'package:uzbur/src/screens/orders/order_details_screen.dart';
import 'package:uzbur/src/screens/orders/orders_screen.dart';
import 'package:uzbur/src/screens/profile/address_map_picker_screen.dart';
import 'package:uzbur/src/screens/profile/addresses_screen.dart';
import 'package:uzbur/src/screens/profile/bonuses_screen.dart';
import 'package:uzbur/src/screens/profile/edit_profile_screen.dart';
import 'package:uzbur/src/screens/profile/profile_screen.dart';
import 'package:uzbur/src/screens/profile/settings_screen.dart';
import 'package:uzbur/src/screens/splash/splash_screen.dart';
import 'package:uzbur/src/state/app_state.dart';
import 'package:uzbur/src/theme/app_theme.dart';
import 'package:uzbur/src/widgets/order_status_view.dart';

const catalog = {
  'settings': {'currency': 'сум', 'cafe_name': 'Uzbur'},
  'categories': [
    {'id': 1, 'name_ru': 'Напитки', 'name_uz': 'Ichimliklar'},
  ],
  'products': [
    {
      'id': 1,
      'category_id': 1,
      'title_ru': 'Чай',
      'title_uz': 'Choy',
      'price': 25000,
      'stock': 9,
      'description_text_ru': 'Зелёный чай',
      'description_text_uz': 'Ko‘k choy',
      'portionOptions': [
        {
          'id': 1,
          'label_ru': 'Маленький',
          'label_uz': 'Kichik',
          'price': 25000,
        },
        {'id': 2, 'label_ru': 'Большой', 'label_uz': 'Katta', 'price': 30000},
      ],
      'modifierGroups': [
        {
          'id': 1,
          'name_ru': 'Добавки',
          'name_uz': 'Qo‘shimchalar',
          'min_qty': 0,
          'max_qty': 2,
          'options': [
            {
              'id': 3,
              'name_ru': 'Лимон',
              'name_uz': 'Limon',
              'price': 500,
              'max_qty': 2,
            },
          ],
        },
      ],
    },
  ],
};

const historyOrder = {
  'id': '425',
  'createdAt': '2026-12-20T12:00:00Z',
  'orderType': 'delivery',
  'status': 'delivered',
  'addressText': '425, Подъезд: 3, Этаж: 4, Комментарий: 123',
  'items': [
    {
      'productId': '1',
      'title': 'Чай (Маленький, Лимон ×2)',
      'price': 26000,
      'quantity': 1,
      'portionId': 1,
      'modifiers': [
        {'id': 3, 'quantity': 2},
      ],
    },
  ],
};
const account = {
  'customer': {'id': 425, 'fullName': '425', 'bonusBalance': 1300},
  'bonusTransactions': [
    {
      'id': 1,
      'externalId': '425',
      'amount': 1300,
      'type': 'earned',
      'createdAt': '2026-12-20T12:00:00Z',
    },
  ],
  'addresses': [
    {
      'id': '1',
      'title': '425',
      'addressLine': '425',
      'entrance': '3',
      'floor': '4',
      'comment': '123',
      'isDefault': true,
    },
  ],
  'orders': [historyOrder],
};
http.Response reply(Object data, [int code = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(data)),
  code,
  headers: {'content-type': 'application/json'},
);

Future<http.Response> fixture(http.Request r) async {
  expect(r.url.host, '127.0.0.1');
  switch (r.url.path) {
    case '/api/public/auth/login':
      return reply({'token': 'test-only', 'account': account});
    case '/api/public/account':
      return reply({'account': account});
    case '/api/public/branches':
      return reply({
        'items': [
          {'id': 1, 'name': '425'},
        ],
      });
    case '/api/public/catalog':
      return reply(catalog);
    case '/api/public/auth/register':
      return reply({
        'requiresOtp': true,
        'requestToken': 'local',
        'phone': '000',
      });
    default:
      fail('Unexpected request ${r.method} ${r.url.path}');
  }
}

Widget localized(AppState state, Widget screen) => AppStateScope(
  appState: state,
  child: AnimatedBuilder(
    animation: state,
    builder: (_, child) => MaterialApp(
      theme: AppTheme.light(),
      locale: state.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: child,
    ),
    child: screen,
  ),
);

Future<void> checkScreens(
  WidgetTester t,
  String lang, {
  Future<void> Function(String, List<String>)? capture,
}) async {
  final uz = lang == 'uz';
  SharedPreferences.setMockInitialValues({'app.locale': lang});
  await http.runWithClient(() async {
    final s = AppState();
    await s.initialize();
    final l = lookupAppLocalizations(s.locale);
    expect(l.localeName, lang);
    Future<void> inspect(String tag, List<String> expected) async {
      final labels = [
        for (final w in t.widgetList<Text>(find.byType(Text)))
          w.data ?? w.textSpan?.toPlainText() ?? '',
        for (final w in t.widgetList<TextField>(find.byType(TextField))) ...[
          w.decoration?.hintText ?? '',
          w.decoration?.errorText ?? '',
        ],
      ].where((text) => text.isNotEmpty).toList();
      for (final value in expected) {
        expect(
          labels.any((text) => text.contains(value)),
          isTrue,
          reason: '$tag: missing "$value" in $labels',
        );
      }
      for (final text in labels) {
        if (text == 'Русский' || text == 'O‘zbek') continue;
        final content = text.replaceAll('Uzbur', '');
        expect(
          content,
          isNot(matches(uz ? RegExp('[А-Яа-яЁё]') : RegExp('[A-Za-z]{2,}'))),
          reason: '$tag: $text',
        );
      }
      if (capture != null) await capture(tag, labels);
    }

    Future<void> page(
      Widget screen,
      List<String> labels, {
      String? name,
    }) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(localized(s, screen));
      await t.pump(const Duration(milliseconds: 300));
      await inspect(name ?? screen.runtimeType.toString(), labels);
    }

    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    await page(const SplashScreen(), []);
    await page(const OnboardingScreen(), [l.skip, l.start, l.onboardingTitle]);
    await page(const HomeScreen(), [
      l.welcomeTo,
      uz ? 'Oilaviy\nkombo' : 'Семейный\nкомбо',
    ]);
    await page(const MenuScreen(), [
      l.menu,
      uz ? '1 ta mahsulot' : '1 позиция',
    ]);
    await tap(find.byIcon(Icons.format_list_bulleted_rounded));
    await inspect('CategoryList', [s.categories.single.title]);
    await page(CategoryScreen(category: s.categories.single), [
      uz ? 'Ichimliklar' : 'Напитки',
      uz ? 'Choy' : 'Чай',
    ]);
    await tap(find.byIcon(Icons.tune_rounded));
    await inspect('CategoryFilters', [l.filtersAll, l.filtersPopular]);
    await page(ProductScreen(product: s.products.single), [
      l.toCart,
      uz ? 'Choy' : 'Чай',
    ]);
    await page(const ProfileScreen(), [l.guest, l.login], name: 'GuestProfile');
    await page(const LoginScreen(), [
      l.login,
      l.phone,
      l.password,
      uz ? 'Akkaunt yo‘qmi?' : 'Нет аккаунта?',
    ]);
    await tap(find.byType(ElevatedButton).first);
    await inspect('LoginValidation', [
      uz ? 'Parolni kiriting' : 'Введите пароль',
    ]);
    await page(const RegisterScreen(), [
      uz ? 'Akkaunt yaratish' : 'Создать аккаунт',
      uz ? 'Akkauntingiz bormi?' : 'Уже есть аккаунт?',
    ]);
    await tap(find.byType(ElevatedButton).first);
    await inspect('RegistrationValidation', [
      l.nameRequired,
      l.fullPhoneRequired,
      l.passwordShort,
    ]);
    await t.enterText(find.byType(TextField).at(0), 'QA');
    await t.enterText(find.byType(TextField).at(1), '+998000000001');
    await t.enterText(find.byType(TextField).at(2), 'demo');
    await tap(find.byType(ElevatedButton).first);
    await inspect('RegistrationOtp', [
      l.smsConfirmation,
      uz ? 'Tasdiqlash' : 'Подтвердить',
    ]);
    await tap(find.text(l.cancel));
    await t.pumpAndSettle();
    expect(find.text(l.smsConfirmation), findsNothing);
    expect(t.testTextInput.isVisible, isFalse);
    await page(const CartScreen(), [l.cartEmpty], name: 'EmptyCart');
    await page(const OrdersScreen(), [l.noOrdersYet], name: 'EmptyOrders');
    await page(const BonusesScreen(), [l.noBonusHistory], name: 'EmptyBonuses');
    final login = await s.loginCustomer(
      phone: '+998000000000',
      password: 'test-only',
    );
    expect(login.ok, isTrue);
    await page(const ProfileScreen(), [l.profile, l.bonuses]);
    await tap(find.text(l.deleteAccount));
    await inspect('DeletePrompt', [l.deleteAccountTitle, l.cancel]);
    await tap(find.text(l.cancel));
    expect(s.authorized, isTrue);
    await page(const EditProfileScreen(), [l.editProfile, l.saveChanges]);
    await page(const SettingsScreen(), [
      l.settings,
      l.language,
      'Русский',
      'O‘zbek',
    ]);
    await page(const AddressesScreen(), [
      l.deliveryAddresses,
      l.addAddress,
      l.defaultAddress,
    ]);
    await tap(find.text(l.addAddress));
    await inspect('AddressSheet', [l.addressTitle, l.findAddressOnMap, l.save]);
    await tap(find.text(l.save));
    await inspect('AddressRequired', [l.addressRequired]);
    await page(const AddressMapPickerScreen(), [
      l.findAddressOnMap,
      l.searchAddressPlaceholder,
      l.confirmAddress,
    ]);
    await page(const BonusesScreen(), [
      l.bonusBalance,
      l.earnedBonuses,
      '+1300',
    ]);
    await page(const OrdersScreen(), [
      l.orders,
      uz ? 'Choy (Kichik, Limon ×2)' : 'Чай (Маленький, Лимон ×2)',
      l.repeatOrder,
    ]);
    await page(OrderDetailsScreen(order: s.orders.single), [
      l.orderDetails,
      l.orderDate,
      l.entrance,
      l.comment,
    ]);
    await s.loadBranches();
    s.addToCart(s.products.single);
    await page(const CartScreen(), [
      l.checkout,
      l.deliveryFee,
      l.payCash,
    ], name: 'DeliveryCart');
    await tap(find.text(l.changeAddress));
    await inspect('DeliveryAddressList', [l.chooseAddress, l.manageAddresses]);
    s.setOrderType(OrderType.pickup);
    await page(const CartScreen(), [
      l.checkout,
      uz ? 'Olib ketish' : 'Самовывоз',
      uz ? 'Joyida' : 'На месте',
    ]);
    // The local build never offers a live card flow.
    expect(find.text(l.payByCard), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  }, () => MockClient(fixture));
}

void main() {
  for (final lang in ['uz', 'ru']) {
    testWidgets('$lang screen and dialog copy uses one language', (t) async {
      t.view.physicalSize = const Size(1440, 3000);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await checkScreens(t, lang);
    });
    testWidgets('$lang cart address waits for confirmation and retries', (
      t,
    ) async {
      t.view.physicalSize = const Size(1206, 2622);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({'app.locale': lang});
      var attempts = 0, orders = 0;
      Map<String, Object?> withAddresses(bool changed) => {
        ...account,
        'addresses': [
          {
            'id': '1',
            'title': 'A',
            'addressLine': 'Old',
            'isDefault': !changed,
          },
          {'id': '2', 'title': 'B', 'addressLine': 'New', 'isDefault': changed},
          for (var i = 3; i < 11; i++)
            {
              'id': '$i',
              'title': '$i',
              'addressLine': '$i',
              'isDefault': false,
            },
        ],
      };
      await http.runWithClient(
        () async {
          final s = AppState();
          await s.initialize();
          final l = lookupAppLocalizations(s.locale);
          expect(
            (await s.loginCustomer(
              phone: '+998000000000',
              password: 'test-only',
            )).ok,
            isTrue,
          );
          s.addToCart(s.products.single);
          await t.pumpWidget(localized(s, const CartScreen()));
          await t.pumpAndSettle();
          await t.tap(find.text(l.changeAddress));
          await t.pumpAndSettle();
          await t.tap(find.text('New'));
          await t.tap(find.text('New'));
          await t.pumpAndSettle();
          expect(attempts, 1);
          expect(s.defaultAddress?.id, '1');
          expect(find.text(l.chooseAddress), findsOneWidget);
          expect(find.text(l.connectionFailed), findsOneWidget);
          await t.tap(find.text('New'));
          await t.pumpAndSettle();
          expect(attempts, 2);
          expect(find.text(l.chooseAddress), findsNothing);
          expect(s.defaultAddress?.id, '2');
          expect(find.text('New'), findsOneWidget);
          expect(orders, 0);
        },
        () => MockClient((r) async {
          if (r.url.path == '/api/public/orders') orders++;
          if (r.url.path == '/api/public/auth/login') {
            return reply({
              'token': 'test-only',
              'account': withAddresses(false),
            });
          }
          if (r.url.path == '/api/public/account/addresses/2' &&
              r.method == 'PUT') {
            attempts++;
            await Future<void>.delayed(const Duration(milliseconds: 250));
            if (attempts == 1) throw http.ClientException('offline');
            return reply({'account': withAddresses(true)});
          }
          return fixture(r);
        }),
      );
    });
    testWidgets('$lang order status labels use app language', (t) async {
      final s = AppState();
      SharedPreferences.setMockInitialValues({'app.locale': lang});
      await http.runWithClient(s.initialize, () => MockClient(fixture));
      await t.pumpWidget(
        localized(
          s,
          Builder(
            builder: (context) {
              final labels = [
                for (final code in [
                  'new',
                  'accepted',
                  'cooking',
                  'ready',
                  'on_way',
                  'delivered',
                  'canceled',
                  'cancelled',
                ])
                  OrderStatusInfo.of(context, code).label,
              ];
              expect(
                labels,
                lang == 'uz'
                    ? [
                        'Yuborildi',
                        'Tasdiqlandi',
                        'Tayyorlanmoqda',
                        'Tayyor',
                        'Yo‘lda',
                        'Yetkazildi',
                        'Bekor qilindi',
                        'Bekor qilindi',
                      ]
                    : [
                        'Отправлен',
                        'Подтверждён',
                        'Готовится',
                        'Готов',
                        'В пути',
                        'Доставлен',
                        'Отменён',
                        'Отменён',
                      ],
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await t.pumpAndSettle();
    });
  }
}
