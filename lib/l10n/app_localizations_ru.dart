// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Uzbur';

  @override
  String get skip => 'Пропустить';

  @override
  String get start => 'Начать';

  @override
  String get onboardingTitle => 'Вкусный фастфуд\nдля семейного\nвремени';

  @override
  String get onboardingSubtitle =>
      'Заказывайте любимые блюда\nбыстро, удобно и красиво';

  @override
  String get welcomeTo => 'Добро пожаловать в';

  @override
  String get searchMenuPlaceholder => 'Поиск по меню...';

  @override
  String get searchDishPlaceholder => 'Найти любимое блюдо...';

  @override
  String get promo => 'АКЦИЯ';

  @override
  String get order => 'Заказать';

  @override
  String get popular => 'Популярное';

  @override
  String get menu => 'Меню';

  @override
  String get home => 'Главная';

  @override
  String get orders => 'Заказы';

  @override
  String get ordersPlaceholder => 'Здесь будут ваши заказы';

  @override
  String get profile => 'Профиль';

  @override
  String get cart => 'Корзина';

  @override
  String get cartEmpty => 'Корзина пустая';

  @override
  String get checkout => 'Оформить заказ';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get payCash => 'Наличными';

  @override
  String get payByCard => 'Картой';

  @override
  String get paymentFailed => 'Не удалось выполнить оплату';

  @override
  String get cardNumber => 'Номер карты';

  @override
  String get expiryDate => 'Срок действия (MM/YY)';

  @override
  String get invalidCardNumber => 'Введите корректный номер карты';

  @override
  String get invalidExpiryDate => 'Введите корректный срок действия';

  @override
  String get smsConfirmation => 'Подтверждение по СМС';

  @override
  String get smsCode => 'Код из СМС';

  @override
  String get invalidSmsCode => 'Введите корректный код';

  @override
  String get confirmPayment => 'Подтвердить оплату';

  @override
  String smsCodeSentTo(Object phone) {
    return 'Код отправлен на номер $phone';
  }

  @override
  String get price => 'Цена';

  @override
  String get toCart => 'В корзину';

  @override
  String get description => 'Описание';

  @override
  String get ingredients => 'Состав';

  @override
  String get recommendations => 'Рекомендации';

  @override
  String get addDrink => 'Добавьте напиток';

  @override
  String get makeOrderTastier => 'Сделайте заказ еще вкуснее';

  @override
  String get goTo => 'Перейти';

  @override
  String unknownRoute(Object routeName) {
    return 'Неизвестный маршрут: $routeName';
  }

  @override
  String get filtersPopular => 'Популярное';

  @override
  String get filtersNew => 'Новинки';

  @override
  String get filtersSpicy => 'Острые';

  @override
  String get filtersCombo => 'Комбо';

  @override
  String get guest => 'Гость';

  @override
  String get loginToGetBonuses => 'Войдите, чтобы копить бонусы';

  @override
  String get deliveryAddresses => 'Адреса доставки';

  @override
  String get addAddress => 'Добавить адрес';

  @override
  String get addressTitle => 'Название адреса';

  @override
  String get addressLine => 'Адрес';

  @override
  String get findAddressOnMap => 'Найти адрес на карте';

  @override
  String get selectedAddress => 'Выбранный адрес';

  @override
  String get confirmAddress => 'Подтвердить адрес';

  @override
  String get searchingAddress => 'Определяем адрес...';

  @override
  String get searchAddressPlaceholder => 'Поиск адреса...';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get coordinates => 'Координаты';

  @override
  String get openInYandexMaps => 'Открыть в Яндекс Картах';

  @override
  String get locationServicesDisabled => 'Сервисы геолокации отключены';

  @override
  String get locationPermissionDenied => 'Нет доступа к геолокации';

  @override
  String get entrance => 'Подъезд';

  @override
  String get floor => 'Этаж';

  @override
  String get comment => 'Комментарий';

  @override
  String get save => 'Сохранить';

  @override
  String get defaultAddress => 'Основной адрес';

  @override
  String get makeDefault => 'Сделать основным';

  @override
  String get edit => 'Изменить';

  @override
  String get delete => 'Удалить';

  @override
  String get bonuses => 'Бонусы';

  @override
  String get bonusBalance => 'Баланс бонусов';

  @override
  String get bonusHint => '1 бонус = 1 сум скидки';

  @override
  String get earnedBonuses => 'Начислено бонусов';

  @override
  String get noBonusHistory => 'История бонусов пока пуста';

  @override
  String get settings => 'Настройки';

  @override
  String get login => 'Вход';

  @override
  String get register => 'Регистрация';

  @override
  String get phoneOrEmail => 'Телефон или электронная почта';

  @override
  String get password => 'Пароль';

  @override
  String get name => 'Имя';

  @override
  String get phone => 'Телефон';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get haveAccount => 'Уже есть аккаунт? Войти';

  @override
  String get noAccount => 'Нет аккаунта? Регистрация';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get logout => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountMessage =>
      'Аккаунт, сохранённые адреса и бонусы будут удалены без возможности восстановления. Вы выйдете из аккаунта на всех устройствах.';

  @override
  String get accountHasOpenOrders => 'Дождитесь завершения активных заказов.';

  @override
  String get insufficientStock =>
      'Товара недостаточно. Уменьшите количество в корзине.';

  @override
  String get cancel => 'Отмена';

  @override
  String get status => 'Статус';

  @override
  String get orderStatusNew => 'Новый';

  @override
  String get orderStatusOnWay => 'В пути';

  @override
  String get orderStatusDelivered => 'Доставлен';

  @override
  String get orderItems => 'Состав заказа';

  @override
  String get repeatOrder => 'Повторить заказ';

  @override
  String get noOrdersYet => 'У вас пока нет заказов';

  @override
  String get orderDetails => 'Детали заказа';

  @override
  String get orderDate => 'Дата заказа';

  @override
  String get total => 'Итого';

  @override
  String get chooseAddress => 'Выберите адрес';

  @override
  String get changeAddress => 'Изменить';

  @override
  String get manageAddresses => 'Управлять адресами';

  @override
  String get noAddressSelected => 'Адрес доставки не выбран';

  @override
  String get deliveryFee => 'Доставка';

  @override
  String get minOrder => 'Минимальный заказ';

  @override
  String get workingHours => 'Часы работы';

  @override
  String get supportPhone => 'Телефон поддержки';

  @override
  String get subtotal => 'Сумма товаров';

  @override
  String get orderTotal => 'Сумма заказа';

  @override
  String get minOrderNotReached => 'Не достигнут минимальный заказ';

  @override
  String get language => 'Язык';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageUzbek => 'O‘zbek';

  @override
  String get currencyUzs => 'сум';

  @override
  String get cartMenuChanged => 'Меню изменилось. Проверьте корзину.';

  @override
  String get catalogRefreshFailed => 'Меню не обновлено. Повторите попытку.';

  @override
  String categoryProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count позиции',
      many: '$count позиций',
      few: '$count позиции',
      one: '$count позиция',
    );
    return '$_temp0';
  }

  @override
  String get familyCombo => 'Семейный\nкомбо';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get fullPhoneRequired => 'Введите номер телефона полностью';

  @override
  String get passwordRequired => 'Введите пароль';

  @override
  String get loginFailed => 'Не удалось выполнить вход';

  @override
  String get registrationFailed => 'Не удалось создать аккаунт';

  @override
  String get registrationConfirmFailed => 'Не удалось подтвердить регистрацию';

  @override
  String get otpMissing =>
      'Не удалось запросить код из СМС. Повторите регистрацию.';

  @override
  String get signInFirst => 'Сначала войдите в аккаунт';

  @override
  String get profileSaveFailed => 'Не удалось сохранить профиль';

  @override
  String get accountDeleteFailed => 'Не удалось удалить аккаунт';

  @override
  String get addressSaveFailed => 'Не удалось сохранить адрес';

  @override
  String get addressUpdateFailed => 'Не удалось обновить адрес';

  @override
  String get addressDeleteFailed => 'Не удалось удалить адрес';

  @override
  String get addressNotFound => 'Адрес не найден';

  @override
  String get branch => 'Филиал';

  @override
  String get chooseBranch => 'Выберите филиал';

  @override
  String get branchResolveFailed => 'Не удалось определить филиал';

  @override
  String get branchesLoadFailed => 'Не удалось загрузить филиалы';

  @override
  String get retry => 'Повторить';

  @override
  String get delivery => 'Доставка';

  @override
  String get atRestaurant => 'В ресторане';

  @override
  String get pickup => 'Самовывоз';

  @override
  String get pickupHint => 'Заберу с собой';

  @override
  String get dineIn => 'На месте';

  @override
  String get dineInHint => 'Поем в ресторане';

  @override
  String get branchClosed => 'Закрыто';

  @override
  String get branchOpen => 'Открыто';

  @override
  String get openAllDay => 'Открыто круглосуточно';

  @override
  String get checkOrderTotal => 'Проверьте сумму заказа';

  @override
  String get paymentStartFailed => 'Не удалось начать оплату';

  @override
  String get paymentConfirmFailed => 'Не удалось подтвердить оплату';

  @override
  String get paymentCancelled => 'Оплата отменена';

  @override
  String get paymentConfirmCancelled => 'Подтверждение оплаты отменено';

  @override
  String paymentOpenFailed(String branchName) {
    return 'Заказ оформлен, но не удалось открыть оплату. Свяжитесь с филиалом «$branchName».';
  }

  @override
  String get choosePayment => 'Выберите способ оплаты';

  @override
  String orderGoesToBranch(String branchName) {
    return 'Заказ будет отправлен в филиал «$branchName»';
  }

  @override
  String get addProducts => 'Добавьте товары в заказ';

  @override
  String get orderFailed => 'Не удалось оформить заказ';

  @override
  String get orderSendFailed => 'Не удалось отправить заказ';

  @override
  String stockShort(String product) {
    return '$product — нет в наличии или недостаточно';
  }

  @override
  String selectAgain(String product) {
    return '$product — выберите заново в меню';
  }

  @override
  String get connectionFailed => 'Ошибка соединения с сервером';

  @override
  String get requestFailed => 'Не удалось выполнить запрос';

  @override
  String get orderConfirmed => 'Подтверждён';

  @override
  String get orderCooking => 'Готовится';

  @override
  String get orderReady => 'Готов';

  @override
  String get orderHandedOver => 'Выдан';

  @override
  String get orderCancelled => 'Отменён';

  @override
  String get orderSent => 'Отправлен';

  @override
  String get orderCancelledNotice => 'Заказ отменён';

  @override
  String get orderAccepted => 'Принят';

  @override
  String selectGroup(String group) {
    return 'Выберите «$group»';
  }

  @override
  String get addedToCart => 'Добавлено в корзину';

  @override
  String get productUnavailable => 'Товар сейчас недоступен';

  @override
  String get sizeLabel => 'Размер';

  @override
  String get requiredOption => 'Обязательно';

  @override
  String get optionalOption => 'По желанию';

  @override
  String chooseCount(int count) {
    return 'Выберите $count';
  }

  @override
  String chooseRange(int min, int max) {
    return 'Выберите от $min до $max';
  }

  @override
  String upToCount(int count) {
    return 'До $count';
  }

  @override
  String get incorrectCredentials => 'Неверный телефон или пароль';

  @override
  String get credentialsRequired => 'Укажите телефон и пароль';

  @override
  String get registrationRequired => 'Укажите имя, телефон и пароль';

  @override
  String get nameRequired => 'Укажите имя';

  @override
  String get phoneLocked => 'Номер телефона нельзя изменить после регистрации';

  @override
  String get phoneUnavailable => 'Номер недоступен для регистрации';

  @override
  String get smsFailed => 'Не удалось отправить СМС';

  @override
  String get smsExpired => 'Код недействителен или истёк';

  @override
  String get wrongCode => 'Неверный код';

  @override
  String get registerAgain => 'Повторите регистрацию';

  @override
  String get requestLimit => 'Слишком много попыток. Попробуйте позже.';

  @override
  String get serviceUnavailable => 'Сервис временно недоступен';

  @override
  String get addressRequired => 'Укажите название и адрес';

  @override
  String get mapAddressRequired => 'Выберите адрес на карте';

  @override
  String get outsideDelivery => 'Адрес вне зоны доставки';

  @override
  String get deliveryUnavailable => 'Доставка сейчас недоступна';

  @override
  String get allClosed => 'Сейчас все филиалы закрыты';

  @override
  String venueClosedHours(String hours) {
    return 'Сейчас заведение закрыто. Часы работы: $hours';
  }

  @override
  String closedBranch(String branchName) {
    return 'Филиал «$branchName» сейчас закрыт';
  }

  @override
  String get checkHistory => 'Проверьте заказ в истории';

  @override
  String get menuOptionsChanged =>
      'Проверьте выбранные размеры и добавки в корзине';

  @override
  String selectionLimit(int count) {
    return 'Можно выбрать не больше $count';
  }

  @override
  String get invalidSession => 'Сеанс оплаты недействителен';

  @override
  String get filtersAll => 'Все';

  @override
  String priceFrom(String price) {
    return 'от $price';
  }

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get passwordShort => 'Минимум 4 символа в пароле';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get increaseQty => 'Увеличить количество';

  @override
  String get decreaseQty => 'Уменьшить количество';

  @override
  String get saveFavorite => 'Добавить в избранное';

  @override
  String get removeFavorite => 'Удалить из избранного';

  @override
  String get openFilters => 'Фильтры';

  @override
  String get showCategories => 'Список категорий';
}
