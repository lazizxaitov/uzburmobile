import '../../l10n/app_localizations.dart';

// The public API currently returns human-readable strings instead of codes.
// Keep that wire format at the boundary, including for older servers.
extension ApiMessages on AppLocalizations {
  String apiError(Object? error, {required int status, String? fallback}) {
    final message = error?.toString().trim() ?? '';
    if (status == 429) return requestLimit;
    switch (message) {
      case 'Укажите телефон и пароль':
        return credentialsRequired;
      case 'Неверный телефон или пароль':
        return incorrectCredentials;
      case 'Укажите телефон':
        return fullPhoneRequired;
      case 'Укажите имя, телефон и пароль':
        return registrationRequired;
      case 'Укажите имя':
        return nameRequired;
      case 'Номер телефона нельзя изменить после регистрации':
        return phoneLocked;
      case 'Номер недоступен для регистрации':
        return phoneUnavailable;
      case 'Не удалось отправить SMS':
      case 'SMS delivery failed':
        return smsFailed;
      case 'Код недействителен или истек':
        return smsExpired;
      case 'Слишком много попыток':
      case 'Too many requests':
        return requestLimit;
      case 'Неверный код':
        return wrongCode;
      case 'Повторите регистрацию':
      case 'Укажите код и идентификатор запроса':
        return registerAgain;
      case 'Есть активные заказы':
        return accountHasOpenOrders;
      case 'Недостаточно товара на складе':
        return insufficientStock;
      case 'Unauthorized':
        return signInFirst;
      case 'API key is not configured':
      case 'Invalid API key':
      case 'OTP is not configured':
        return serviceUnavailable;
      case 'Укажите название и адрес':
        return addressRequired;
      case 'Not found':
      case 'Invalid id':
        return addressNotFound;
      case 'Выберите филиал':
        return chooseBranch;
      case 'Выберите адрес':
        return chooseAddress;
      case 'Некорректные координаты адреса':
      case 'Выберите адрес на карте':
        return mapAddressRequired;
      case 'Ваш адрес вне зоны доставки наших филиалов':
      case 'Адрес находится вне зоны доставки':
        return outsideDelivery;
      case 'Зона доставки не настроена':
      case 'Часы работы настроены неверно':
        return deliveryUnavailable;
      case 'Сейчас все филиалы закрыты':
        return allClosed;
      case 'Некорректная сумма':
        return checkOrderTotal;
      case 'Некорректный номер карты':
        return invalidCardNumber;
      case 'Некорректный срок карты':
        return invalidExpiryDate;
      case 'Некорректный код подтверждения':
        return invalidSmsCode;
      case 'Некорректная сессия':
        return invalidSession;
      case 'Ошибка оплаты':
        return paymentFailed;
      case 'Ошибка подтверждения оплаты':
        return paymentConfirmFailed;
      case 'Проверьте заказ в истории':
        return checkHistory;
      case 'Добавьте товары в заказ':
        return addProducts;
      case 'Часть товаров не найдена':
      case 'Один из товаров сейчас недоступен':
        return cartMenuChanged;
    }
    final closed = RegExp(
      r'^Филиал «(.+)» сейчас закрыт(?: \(работает ([0-9:– —-]+)\))?$',
    ).firstMatch(message);
    if (closed != null) {
      final name = closedBranch(closed[1]!);
      return closed[2] == null ? name : '$name · ${closed[2]}';
    }
    final hours = RegExp(
      r'^Сейчас заведение закрыто\. Часы работы: ([0-9:– —-]+)$',
    ).firstMatch(message);
    if (hours != null) return venueClosedHours(hours[1]!);
    final minimum = RegExp(r'^Минимальный заказ (\d+)$').firstMatch(message);
    if (minimum != null) return '$minOrder: ${minimum[1]} $currencyUzs';
    final limit = RegExp(
      r'^«.+»: можно выбрать не больше (\d+)$',
    ).firstMatch(message);
    if (limit != null) return selectionLimit(int.parse(limit[1]!));
    if (message.startsWith('Размер товара «') ||
        message.startsWith('Опция товара «') ||
        message.startsWith('Слишком много «') ||
        message.startsWith('Для «')) {
      return menuOptionsChanged;
    }
    return fallback ?? requestFailed;
  }
}
