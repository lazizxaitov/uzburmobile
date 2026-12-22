// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Uzbur';

  @override
  String get skip => 'O‘tkazib yuborish';

  @override
  String get start => 'Boshlash';

  @override
  String get onboardingTitle => 'Oilaviy dam olish\nuchun mazali\ntezkor taom';

  @override
  String get onboardingSubtitle =>
      'Sevimli taomlarni\ntez, qulay va chiroyli buyurtma qiling';

  @override
  String get welcomeTo => 'Xush kelibsiz';

  @override
  String get searchMenuPlaceholder => 'Menyu bo‘yicha qidirish...';

  @override
  String get searchDishPlaceholder => 'Sevimli taomingizni toping...';

  @override
  String get promo => 'AKSIYA';

  @override
  String get order => 'Buyurtma';

  @override
  String get popular => 'Ommabop';

  @override
  String get menu => 'Menyu';

  @override
  String get home => 'Bosh sahifa';

  @override
  String get orders => 'Buyurtmalar';

  @override
  String get ordersPlaceholder => 'Bu yerda buyurtmalaringiz bo‘ladi';

  @override
  String get profile => 'Profil';

  @override
  String get cart => 'Savat';

  @override
  String get cartEmpty => 'Savat bo‘sh';

  @override
  String get checkout => 'Buyurtmani rasmiylashtirish';

  @override
  String get paymentMethod => 'To‘lov usuli';

  @override
  String get payCash => 'Naqd pul';

  @override
  String get payByCard => 'Karta orqali';

  @override
  String get paymentFailed => 'To‘lovni amalga oshirib bo‘lmadi';

  @override
  String get cardNumber => 'Karta raqami';

  @override
  String get expiryDate => 'Amal qilish muddati (MM/YY)';

  @override
  String get invalidCardNumber => 'To‘g‘ri karta raqamini kiriting';

  @override
  String get invalidExpiryDate => 'To‘g‘ri amal qilish muddatini kiriting';

  @override
  String get smsConfirmation => 'SMS tasdiqlash';

  @override
  String get smsCode => 'SMS kodi';

  @override
  String get invalidSmsCode => 'To‘g‘ri kodni kiriting';

  @override
  String get confirmPayment => 'To‘lovni tasdiqlash';

  @override
  String smsCodeSentTo(Object phone) {
    return 'Kod ushbu raqamga yuborildi: $phone';
  }

  @override
  String get price => 'Narx';

  @override
  String get toCart => 'Savatga';

  @override
  String get description => 'Tavsif';

  @override
  String get ingredients => 'Tarkibi';

  @override
  String get recommendations => 'Tavsiyalar';

  @override
  String get addDrink => 'Ichimlik qo‘shing';

  @override
  String get makeOrderTastier => 'Buyurtmangizni yanada mazali qiling';

  @override
  String get goTo => 'O‘tish';

  @override
  String unknownRoute(Object routeName) {
    return 'Noma’lum yo‘l: $routeName';
  }

  @override
  String get filtersPopular => 'Ommabop';

  @override
  String get filtersNew => 'Yangilar';

  @override
  String get filtersSpicy => 'Achchiq';

  @override
  String get filtersCombo => 'Kombo';

  @override
  String get guest => 'Mehmon';

  @override
  String get loginToGetBonuses => 'Bonus to‘plash uchun kiring';

  @override
  String get deliveryAddresses => 'Yetkazib berish manzillari';

  @override
  String get addAddress => 'Manzil qo‘shish';

  @override
  String get addressTitle => 'Manzil nomi';

  @override
  String get addressLine => 'Manzil';

  @override
  String get findAddressOnMap => 'Manzilni xaritadan topish';

  @override
  String get selectedAddress => 'Tanlangan manzil';

  @override
  String get confirmAddress => 'Manzilni tasdiqlash';

  @override
  String get searchingAddress => 'Manzil aniqlanmoqda...';

  @override
  String get searchAddressPlaceholder => 'Manzilni qidirish...';

  @override
  String get nothingFound => 'Hech narsa topilmadi';

  @override
  String get coordinates => 'Koordinatalar';

  @override
  String get openInYandexMaps => 'Yandex Xaritalarda ochish';

  @override
  String get locationServicesDisabled => 'Geolokatsiya xizmati o‘chiq';

  @override
  String get locationPermissionDenied => 'Geolokatsiyaga ruxsat berilmagan';

  @override
  String get entrance => 'Podyezd';

  @override
  String get floor => 'Qavat';

  @override
  String get comment => 'Izoh';

  @override
  String get save => 'Saqlash';

  @override
  String get defaultAddress => 'Asosiy manzil';

  @override
  String get makeDefault => 'Asosiy qilish';

  @override
  String get edit => 'Tahrirlash';

  @override
  String get delete => 'O‘chirish';

  @override
  String get bonuses => 'Bonuslar';

  @override
  String get bonusBalance => 'Bonus balansi';

  @override
  String get bonusHint => '1 bonus = 1 so‘m chegirma';

  @override
  String get earnedBonuses => 'Hisoblangan bonuslar';

  @override
  String get noBonusHistory => 'Bonuslar tarixi hozircha bo‘sh';

  @override
  String get settings => 'Sozlamalar';

  @override
  String get login => 'Kirish';

  @override
  String get register => 'Ro‘yxatdan o‘tish';

  @override
  String get phoneOrEmail => 'Telefon yoki elektron pochta';

  @override
  String get password => 'Parol';

  @override
  String get name => 'Ism';

  @override
  String get phone => 'Telefon';

  @override
  String get createAccount => 'Akkaunt yaratish';

  @override
  String get haveAccount => 'Akkauntingiz bormi? Kirish';

  @override
  String get noAccount => 'Akkaunt yo‘qmi? Ro‘yxatdan o‘tish';

  @override
  String get continueLabel => 'Davom etish';

  @override
  String get editProfile => 'Profilni tahrirlash';

  @override
  String get saveChanges => 'O‘zgarishlarni saqlash';

  @override
  String get logout => 'Chiqish';

  @override
  String get deleteAccount => 'Akkauntni o‘chirish';

  @override
  String get deleteAccountTitle => 'Akkaunt o‘chirilsinmi?';

  @override
  String get deleteAccountMessage =>
      'Akkaunt, saqlangan manzillar va bonuslar butunlay o‘chiriladi. Barcha qurilmalarda akkauntdan chiqasiz.';

  @override
  String get accountHasOpenOrders =>
      'Avval faol buyurtmalar yakunlanishini kuting.';

  @override
  String get insufficientStock =>
      'Mahsulot yetarli emas. Savatdagi sonini kamaytiring.';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get status => 'Holati';

  @override
  String get orderStatusNew => 'Yangi';

  @override
  String get orderStatusOnWay => 'Yo‘lda';

  @override
  String get orderStatusDelivered => 'Yetkazildi';

  @override
  String get orderItems => 'Buyurtma tarkibi';

  @override
  String get repeatOrder => 'Takrorlash';

  @override
  String get noOrdersYet => 'Sizda hali buyurtmalar yo‘q';

  @override
  String get orderDetails => 'Buyurtma tafsilotlari';

  @override
  String get orderDate => 'Buyurtma sanasi';

  @override
  String get total => 'Jami';

  @override
  String get chooseAddress => 'Manzilni tanlang';

  @override
  String get changeAddress => 'O‘zgartirish';

  @override
  String get manageAddresses => 'Manzillarni boshqarish';

  @override
  String get noAddressSelected => 'Yetkazib berish manzili tanlanmagan';

  @override
  String get deliveryFee => 'Yetkazib berish';

  @override
  String get minOrder => 'Minimal buyurtma';

  @override
  String get workingHours => 'Ish vaqti';

  @override
  String get supportPhone => 'Qo‘llab-quvvatlash telefoni';

  @override
  String get subtotal => 'Tovarlar summasi';

  @override
  String get orderTotal => 'Buyurtma summasi';

  @override
  String get minOrderNotReached => 'Minimal buyurtma summasiga yetmadi';

  @override
  String get language => 'Til';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageUzbek => 'O‘zbek';

  @override
  String get currencyUzs => 'so‘m';

  @override
  String get cartMenuChanged => 'Menyu o‘zgardi. Savatni tekshiring.';

  @override
  String get catalogRefreshFailed => 'Menyu yangilanmadi. Qayta urining.';

  @override
  String categoryProductCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get familyCombo => 'Oilaviy\nkombo';

  @override
  String get confirm => 'Tasdiqlash';

  @override
  String get fullPhoneRequired => 'Telefon raqamini to‘liq kiriting';

  @override
  String get passwordRequired => 'Parolni kiriting';

  @override
  String get loginFailed => 'Kirish amalga oshmadi';

  @override
  String get registrationFailed => 'Akkaunt yaratib bo‘lmadi';

  @override
  String get registrationConfirmFailed =>
      'Ro‘yxatdan o‘tishni tasdiqlab bo‘lmadi';

  @override
  String get otpMissing =>
      'SMS kodini so‘rab bo‘lmadi. Qayta ro‘yxatdan o‘ting.';

  @override
  String get signInFirst => 'Avval akkauntingizga kiring';

  @override
  String get profileSaveFailed => 'Profilni saqlab bo‘lmadi';

  @override
  String get accountDeleteFailed => 'Akkauntni o‘chirib bo‘lmadi';

  @override
  String get addressSaveFailed => 'Manzilni saqlab bo‘lmadi';

  @override
  String get addressUpdateFailed => 'Manzilni yangilab bo‘lmadi';

  @override
  String get addressDeleteFailed => 'Manzilni o‘chirib bo‘lmadi';

  @override
  String get addressNotFound => 'Manzil topilmadi';

  @override
  String get branch => 'Filial';

  @override
  String get chooseBranch => 'Filialni tanlang';

  @override
  String get branchResolveFailed => 'Filialni aniqlab bo‘lmadi';

  @override
  String get branchesLoadFailed => 'Filiallarni yuklab bo‘lmadi';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get delivery => 'Yetkazib berish';

  @override
  String get atRestaurant => 'Restoranda';

  @override
  String get pickup => 'Olib ketish';

  @override
  String get pickupHint => 'O‘zim olib ketaman';

  @override
  String get dineIn => 'Joyida';

  @override
  String get dineInHint => 'Restoranda yeyman';

  @override
  String get branchClosed => 'Yopiq';

  @override
  String get branchOpen => 'Ochiq';

  @override
  String get openAllDay => 'Kun-u tun ochiq';

  @override
  String get checkOrderTotal => 'Buyurtma summasini tekshiring';

  @override
  String get paymentStartFailed => 'To‘lovni boshlab bo‘lmadi';

  @override
  String get paymentConfirmFailed => 'To‘lovni tasdiqlab bo‘lmadi';

  @override
  String get paymentCancelled => 'To‘lov bekor qilindi';

  @override
  String get paymentConfirmCancelled => 'To‘lovni tasdiqlash bekor qilindi';

  @override
  String paymentOpenFailed(String branchName) {
    return 'Buyurtma qabul qilindi, lekin to‘lov sahifasi ochilmadi. «$branchName» filiali bilan bog‘laning.';
  }

  @override
  String get choosePayment => 'To‘lov usulini tanlang';

  @override
  String orderGoesToBranch(String branchName) {
    return 'Buyurtma «$branchName» filialiga yuboriladi';
  }

  @override
  String get addProducts => 'Buyurtmaga mahsulot qo‘shing';

  @override
  String get orderFailed => 'Buyurtmani rasmiylashtirib bo‘lmadi';

  @override
  String get orderSendFailed => 'Buyurtmani yuborib bo‘lmadi';

  @override
  String stockShort(String product) {
    return '$product — mavjud emas yoki yetarli emas';
  }

  @override
  String selectAgain(String product) {
    return '$product — menyudan qayta tanlang';
  }

  @override
  String get connectionFailed => 'Server bilan bog‘lanib bo‘lmadi';

  @override
  String get requestFailed => 'So‘rovni bajarib bo‘lmadi';

  @override
  String get orderConfirmed => 'Tasdiqlandi';

  @override
  String get orderCooking => 'Tayyorlanmoqda';

  @override
  String get orderReady => 'Tayyor';

  @override
  String get orderHandedOver => 'Topshirildi';

  @override
  String get orderCancelled => 'Bekor qilindi';

  @override
  String get orderSent => 'Yuborildi';

  @override
  String get orderCancelledNotice => 'Buyurtma bekor qilindi';

  @override
  String get orderAccepted => 'Qabul';

  @override
  String selectGroup(String group) {
    return '«$group» bo‘limidan tanlang';
  }

  @override
  String get addedToCart => 'Savatga qo‘shildi';

  @override
  String get productUnavailable => 'Mahsulot hozir mavjud emas';

  @override
  String get sizeLabel => 'O‘lcham';

  @override
  String get requiredOption => 'Majburiy';

  @override
  String get optionalOption => 'Ixtiyoriy';

  @override
  String chooseCount(int count) {
    return '$count ta tanlang';
  }

  @override
  String chooseRange(int min, int max) {
    return '$min dan $max gacha tanlang';
  }

  @override
  String upToCount(int count) {
    return '$count tagacha';
  }

  @override
  String get incorrectCredentials => 'Telefon raqami yoki parol noto‘g‘ri';

  @override
  String get credentialsRequired => 'Telefon raqami va parolni kiriting';

  @override
  String get registrationRequired => 'Ism, telefon raqami va parolni kiriting';

  @override
  String get nameRequired => 'Ismingizni kiriting';

  @override
  String get phoneLocked =>
      'Ro‘yxatdan o‘tgach telefon raqamini o‘zgartirib bo‘lmaydi';

  @override
  String get phoneUnavailable => 'Bu raqam bilan ro‘yxatdan o‘tib bo‘lmaydi';

  @override
  String get smsFailed => 'SMS yuborib bo‘lmadi';

  @override
  String get smsExpired => 'Kod yaroqsiz yoki muddati tugagan';

  @override
  String get wrongCode => 'Kod noto‘g‘ri';

  @override
  String get registerAgain => 'Qayta ro‘yxatdan o‘ting';

  @override
  String get requestLimit =>
      'Urinishlar juda ko‘p. Keyinroq qayta urinib ko‘ring.';

  @override
  String get serviceUnavailable => 'Xizmat vaqtincha ishlamayapti';

  @override
  String get addressRequired => 'Manzil nomi va manzilni kiriting';

  @override
  String get mapAddressRequired => 'Xaritadan manzilni tanlang';

  @override
  String get outsideDelivery => 'Manzil yetkazib berish hududidan tashqarida';

  @override
  String get deliveryUnavailable => 'Hozir yetkazib berish imkoni yo‘q';

  @override
  String get allClosed => 'Hozir barcha filiallar yopiq';

  @override
  String venueClosedHours(String hours) {
    return 'Hozir yopiq. Ish vaqti: $hours';
  }

  @override
  String closedBranch(String branchName) {
    return 'Hozir «$branchName» filiali yopiq';
  }

  @override
  String get checkHistory => 'Buyurtmani tarixdan tekshiring';

  @override
  String get menuOptionsChanged =>
      'Savatdagi o‘lcham va qo‘shimchalarni tekshiring';

  @override
  String selectionLimit(int count) {
    return 'Ko‘pi bilan $count ta tanlash mumkin';
  }

  @override
  String get invalidSession => 'To‘lov seansi yaroqsiz';

  @override
  String get filtersAll => 'Barchasi';

  @override
  String priceFrom(String price) {
    return '${price}dan';
  }

  @override
  String get clearSearch => 'Qidiruvni tozalash';

  @override
  String get passwordShort => 'Parol kamida 4 belgidan iborat bo‘lsin';

  @override
  String get showPassword => 'Parolni ko‘rsatish';

  @override
  String get hidePassword => 'Parolni yashirish';

  @override
  String get increaseQty => 'Miqdorni oshirish';

  @override
  String get decreaseQty => 'Miqdorni kamaytirish';

  @override
  String get saveFavorite => 'Sevimlilarga qo‘shish';

  @override
  String get removeFavorite => 'Sevimlilardan olib tashlash';

  @override
  String get openFilters => 'Filtrlar';

  @override
  String get showCategories => 'Kategoriyalar ro‘yxati';
}
