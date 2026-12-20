final class AppConfig {
  static final adminBaseUrl = _normalizeBaseUrl(
    const String.fromEnvironment(
      'ADMIN_BASE_URL',
      defaultValue: 'https://uzburadmin.uz',
    ),
  );

  static const mobileApiKey = String.fromEnvironment(
    'MOBILE_API_KEY',
    defaultValue: '',
  );

  static const yandexMapkitApiKey = String.fromEnvironment(
    'YANDEX_MAPKIT_API_KEY',
    defaultValue: '34707a56-e9c9-4d59-baab-d54e3aaa1a83',
  );

  static const yandexGeocoderApiKey = String.fromEnvironment(
    'YANDEX_GEOCODER_API_KEY',
    defaultValue: 'eccff22f-4650-413c-a38f-97ef869a7958',
  );

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'https://uzburadmin.uz';
    }
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
