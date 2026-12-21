import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Uzbur'**
  String get appTitle;

  /// No description provided for @skip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get start;

  /// No description provided for @onboardingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вкусный фастфуд\nдля семейного\nвремени'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Заказывайте любимые блюда\nбыстро, удобно и красиво'**
  String get onboardingSubtitle;

  /// No description provided for @welcomeTo.
  ///
  /// In ru, this message translates to:
  /// **'Добро пожаловать в'**
  String get welcomeTo;

  /// No description provided for @searchMenuPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по меню...'**
  String get searchMenuPlaceholder;

  /// No description provided for @searchDishPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Найти любимое блюдо...'**
  String get searchDishPlaceholder;

  /// No description provided for @promo.
  ///
  /// In ru, this message translates to:
  /// **'АКЦИЯ'**
  String get promo;

  /// No description provided for @order.
  ///
  /// In ru, this message translates to:
  /// **'Заказать'**
  String get order;

  /// No description provided for @popular.
  ///
  /// In ru, this message translates to:
  /// **'Популярное'**
  String get popular;

  /// No description provided for @menu.
  ///
  /// In ru, this message translates to:
  /// **'Меню'**
  String get menu;

  /// No description provided for @home.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get home;

  /// No description provided for @orders.
  ///
  /// In ru, this message translates to:
  /// **'Заказы'**
  String get orders;

  /// No description provided for @ordersPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Здесь будут ваши заказы'**
  String get ordersPlaceholder;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @cart.
  ///
  /// In ru, this message translates to:
  /// **'Корзина'**
  String get cart;

  /// No description provided for @cartEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Корзина пустая'**
  String get cartEmpty;

  /// No description provided for @checkout.
  ///
  /// In ru, this message translates to:
  /// **'Оформить заказ'**
  String get checkout;

  /// No description provided for @paymentMethod.
  ///
  /// In ru, this message translates to:
  /// **'Способ оплаты'**
  String get paymentMethod;

  /// No description provided for @payCash.
  ///
  /// In ru, this message translates to:
  /// **'Наличными'**
  String get payCash;

  /// No description provided for @payByCard.
  ///
  /// In ru, this message translates to:
  /// **'Картой'**
  String get payByCard;

  /// No description provided for @paymentFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить оплату'**
  String get paymentFailed;

  /// No description provided for @cardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер карты'**
  String get cardNumber;

  /// No description provided for @expiryDate.
  ///
  /// In ru, this message translates to:
  /// **'Срок действия (MM/YY)'**
  String get expiryDate;

  /// No description provided for @invalidCardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный номер карты'**
  String get invalidCardNumber;

  /// No description provided for @invalidExpiryDate.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный срок действия'**
  String get invalidExpiryDate;

  /// No description provided for @smsConfirmation.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение по СМС'**
  String get smsConfirmation;

  /// No description provided for @smsCode.
  ///
  /// In ru, this message translates to:
  /// **'Код из СМС'**
  String get smsCode;

  /// No description provided for @invalidSmsCode.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный код'**
  String get invalidSmsCode;

  /// No description provided for @confirmPayment.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить оплату'**
  String get confirmPayment;

  /// No description provided for @smsCodeSentTo.
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен на номер {phone}'**
  String smsCodeSentTo(Object phone);

  /// No description provided for @price.
  ///
  /// In ru, this message translates to:
  /// **'Цена'**
  String get price;

  /// No description provided for @toCart.
  ///
  /// In ru, this message translates to:
  /// **'В корзину'**
  String get toCart;

  /// No description provided for @description.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get description;

  /// No description provided for @ingredients.
  ///
  /// In ru, this message translates to:
  /// **'Состав'**
  String get ingredients;

  /// No description provided for @recommendations.
  ///
  /// In ru, this message translates to:
  /// **'Рекомендации'**
  String get recommendations;

  /// No description provided for @addDrink.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте напиток'**
  String get addDrink;

  /// No description provided for @makeOrderTastier.
  ///
  /// In ru, this message translates to:
  /// **'Сделайте заказ еще вкуснее'**
  String get makeOrderTastier;

  /// No description provided for @goTo.
  ///
  /// In ru, this message translates to:
  /// **'Перейти'**
  String get goTo;

  /// No description provided for @unknownRoute.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестный маршрут: {routeName}'**
  String unknownRoute(Object routeName);

  /// No description provided for @filtersPopular.
  ///
  /// In ru, this message translates to:
  /// **'Популярное'**
  String get filtersPopular;

  /// No description provided for @filtersNew.
  ///
  /// In ru, this message translates to:
  /// **'Новинки'**
  String get filtersNew;

  /// No description provided for @filtersSpicy.
  ///
  /// In ru, this message translates to:
  /// **'Острые'**
  String get filtersSpicy;

  /// No description provided for @filtersCombo.
  ///
  /// In ru, this message translates to:
  /// **'Комбо'**
  String get filtersCombo;

  /// No description provided for @guest.
  ///
  /// In ru, this message translates to:
  /// **'Гость'**
  String get guest;

  /// No description provided for @loginToGetBonuses.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы копить бонусы'**
  String get loginToGetBonuses;

  /// No description provided for @deliveryAddresses.
  ///
  /// In ru, this message translates to:
  /// **'Адреса доставки'**
  String get deliveryAddresses;

  /// No description provided for @addAddress.
  ///
  /// In ru, this message translates to:
  /// **'Добавить адрес'**
  String get addAddress;

  /// No description provided for @addressTitle.
  ///
  /// In ru, this message translates to:
  /// **'Название адреса'**
  String get addressTitle;

  /// No description provided for @addressLine.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get addressLine;

  /// No description provided for @findAddressOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Найти адрес на карте'**
  String get findAddressOnMap;

  /// No description provided for @selectedAddress.
  ///
  /// In ru, this message translates to:
  /// **'Выбранный адрес'**
  String get selectedAddress;

  /// No description provided for @confirmAddress.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить адрес'**
  String get confirmAddress;

  /// No description provided for @searchingAddress.
  ///
  /// In ru, this message translates to:
  /// **'Определяем адрес...'**
  String get searchingAddress;

  /// No description provided for @searchAddressPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Поиск адреса...'**
  String get searchAddressPlaceholder;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get nothingFound;

  /// No description provided for @coordinates.
  ///
  /// In ru, this message translates to:
  /// **'Координаты'**
  String get coordinates;

  /// No description provided for @openInYandexMaps.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в Яндекс Картах'**
  String get openInYandexMaps;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Сервисы геолокации отключены'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к геолокации'**
  String get locationPermissionDenied;

  /// No description provided for @entrance.
  ///
  /// In ru, this message translates to:
  /// **'Подъезд'**
  String get entrance;

  /// No description provided for @floor.
  ///
  /// In ru, this message translates to:
  /// **'Этаж'**
  String get floor;

  /// No description provided for @comment.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий'**
  String get comment;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @defaultAddress.
  ///
  /// In ru, this message translates to:
  /// **'Основной адрес'**
  String get defaultAddress;

  /// No description provided for @makeDefault.
  ///
  /// In ru, this message translates to:
  /// **'Сделать основным'**
  String get makeDefault;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @bonuses.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы'**
  String get bonuses;

  /// No description provided for @bonusBalance.
  ///
  /// In ru, this message translates to:
  /// **'Баланс бонусов'**
  String get bonusBalance;

  /// No description provided for @bonusHint.
  ///
  /// In ru, this message translates to:
  /// **'1 бонус = 1 сум скидки'**
  String get bonusHint;

  /// No description provided for @earnedBonuses.
  ///
  /// In ru, this message translates to:
  /// **'Начислено бонусов'**
  String get earnedBonuses;

  /// No description provided for @noBonusHistory.
  ///
  /// In ru, this message translates to:
  /// **'История бонусов пока пуста'**
  String get noBonusHistory;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @login.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get login;

  /// No description provided for @register.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get register;

  /// No description provided for @phoneOrEmail.
  ///
  /// In ru, this message translates to:
  /// **'Телефон или Email'**
  String get phoneOrEmail;

  /// No description provided for @password.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get phone;

  /// No description provided for @createAccount.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт? Войти'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта? Регистрация'**
  String get noAccount;

  /// No description provided for @continueLabel.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get continueLabel;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения'**
  String get saveChanges;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In ru, this message translates to:
  /// **'После подтверждения приложение выйдет из текущего аккаунта.'**
  String get deleteAccountMessage;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @status.
  ///
  /// In ru, this message translates to:
  /// **'Статус'**
  String get status;

  /// No description provided for @orderStatusNew.
  ///
  /// In ru, this message translates to:
  /// **'Новый'**
  String get orderStatusNew;

  /// No description provided for @orderStatusOnWay.
  ///
  /// In ru, this message translates to:
  /// **'В пути'**
  String get orderStatusOnWay;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In ru, this message translates to:
  /// **'Доставлен'**
  String get orderStatusDelivered;

  /// No description provided for @orderItems.
  ///
  /// In ru, this message translates to:
  /// **'Состав заказа'**
  String get orderItems;

  /// No description provided for @repeatOrder.
  ///
  /// In ru, this message translates to:
  /// **'Повторить заказ'**
  String get repeatOrder;

  /// No description provided for @noOrdersYet.
  ///
  /// In ru, this message translates to:
  /// **'У вас пока нет заказов'**
  String get noOrdersYet;

  /// No description provided for @orderDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали заказа'**
  String get orderDetails;

  /// No description provided for @orderDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата заказа'**
  String get orderDate;

  /// No description provided for @total.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get total;

  /// No description provided for @chooseAddress.
  ///
  /// In ru, this message translates to:
  /// **'Выберите адрес'**
  String get chooseAddress;

  /// No description provided for @changeAddress.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get changeAddress;

  /// No description provided for @manageAddresses.
  ///
  /// In ru, this message translates to:
  /// **'Управлять адресами'**
  String get manageAddresses;

  /// No description provided for @noAddressSelected.
  ///
  /// In ru, this message translates to:
  /// **'Адрес доставки не выбран'**
  String get noAddressSelected;

  /// No description provided for @deliveryFee.
  ///
  /// In ru, this message translates to:
  /// **'Доставка'**
  String get deliveryFee;

  /// No description provided for @minOrder.
  ///
  /// In ru, this message translates to:
  /// **'Минимальный заказ'**
  String get minOrder;

  /// No description provided for @workingHours.
  ///
  /// In ru, this message translates to:
  /// **'Часы работы'**
  String get workingHours;

  /// No description provided for @supportPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон поддержки'**
  String get supportPhone;

  /// No description provided for @subtotal.
  ///
  /// In ru, this message translates to:
  /// **'Сумма товаров'**
  String get subtotal;

  /// No description provided for @orderTotal.
  ///
  /// In ru, this message translates to:
  /// **'Сумма заказа'**
  String get orderTotal;

  /// No description provided for @minOrderNotReached.
  ///
  /// In ru, this message translates to:
  /// **'Не достигнут минимальный заказ'**
  String get minOrderNotReached;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @languageRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageUzbek.
  ///
  /// In ru, this message translates to:
  /// **'O‘zbek'**
  String get languageUzbek;

  /// No description provided for @currencyUzs.
  ///
  /// In ru, this message translates to:
  /// **'сум'**
  String get currencyUzs;

  /// No description provided for @cartMenuChanged.
  ///
  /// In ru, this message translates to:
  /// **'Меню изменилось. Проверьте корзину.'**
  String get cartMenuChanged;

  /// No description provided for @catalogRefreshFailed.
  ///
  /// In ru, this message translates to:
  /// **'Меню не обновлено. Повторите попытку.'**
  String get catalogRefreshFailed;

  /// No description provided for @categoryProductCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} позиция} few{{count} позиции} many{{count} позиций} other{{count} позиции}}'**
  String categoryProductCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
