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
  String get phoneOrEmail => 'Telefon yoki Email';

  @override
  String get password => 'Parol';

  @override
  String get name => 'Ism';

  @override
  String get phone => 'Telefon';

  @override
  String get createAccount => 'Akкаунт yaratish';

  @override
  String get haveAccount => 'Akкаунtingiz bormi? Kirish';

  @override
  String get noAccount => 'Akкаунt yo‘qmi? Ro‘yxatdan o‘tish';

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
      'Tasdiqlangandan so‘ng ilova joriy akkauntdan chiqadi.';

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
}
