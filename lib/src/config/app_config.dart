final class AppConfig {
  // Debug/test builds never fall back to the production API.
  static const local =
      !bool.fromEnvironment('dart.vm.product') ||
      bool.fromEnvironment('UZBUR_LOCAL');
  static final adminBaseUrl = local
      ? localOrigin(const String.fromEnvironment('ADMIN_BASE_URL'))
      : _normalizeBaseUrl(
          const String.fromEnvironment(
            'ADMIN_BASE_URL',
            defaultValue: 'https://uzburadmin.uz',
          ),
        );

  static const mobileApiKey = local
      ? String.fromEnvironment('MOBILE_API_KEY')
      : String.fromEnvironment('MOBILE_API_KEY', defaultValue: '');

  static const yandexMapkitApiKey = local
      ? ''
      : String.fromEnvironment(
          'YANDEX_MAPKIT_API_KEY',
          defaultValue: '34707a56-e9c9-4d59-baab-d54e3aaa1a83',
        );

  static const yandexGeocoderApiKey = local
      ? ''
      : String.fromEnvironment(
          'YANDEX_GEOCODER_API_KEY',
          defaultValue: 'eccff22f-4650-413c-a38f-97ef869a7958',
        );

  static String localOrigin(String value) {
    if (value.isEmpty) return 'http://127.0.0.1:9';
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'http' ||
        uri.host != '127.0.0.1' ||
        !uri.hasPort ||
        uri.port < 1 ||
        uri.port > 65535 ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw StateError('Local builds require http://127.0.0.1:<port>');
    }
    return uri.origin;
  }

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
