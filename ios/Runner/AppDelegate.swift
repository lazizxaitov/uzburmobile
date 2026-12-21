import Flutter
import UIKit
#if UZBUR_LOCAL || targetEnvironment(simulator)
import shared_preferences_foundation
import package_info_plus
#else
import YandexMapsMobile
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    #if !UZBUR_LOCAL && !targetEnvironment(simulator)
    YMKMapKit.setLocale(mapKitLocale())
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "YANDEX_MAPKIT_API_KEY") as? String {
      YMKMapKit.setApiKey(apiKey)
    }
    #endif
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    #if UZBUR_LOCAL || targetEnvironment(simulator)
    // The map plugin starts YMKMapKit at registration, before any map is shown.
    let registry = engineBridge.pluginRegistry
    if let prefs = registry.registrar(forPlugin: "SharedPreferencesPlugin") {
      SharedPreferencesPlugin.register(with: prefs)
    }
    if let info = registry.registrar(forPlugin: "FPPPackageInfoPlusPlugin") {
      FPPPackageInfoPlusPlugin.register(with: info)
    }
    #else
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    #endif
  }
}

// MapKit needs the language before plugin registration. Match the supported
// languages and legacy SharedPreferences key used by the Flutter app.
private func mapKitLocale(
  saved: String? = UserDefaults.standard.string(forKey: "flutter.app.locale"),
  preferred: [String] = Locale.preferredLanguages
) -> String {
  let languages = [saved].compactMap { $0 } + preferred
  for language in languages {
    switch language.components(separatedBy: CharacterSet(charactersIn: "-_")).first {
    case "uz": return "uz_UZ"
    case "ru": return "ru_RU"
    default: continue
    }
  }
  return "ru_RU"
}
