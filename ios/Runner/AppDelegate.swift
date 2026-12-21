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
    YMKMapKit.setLocale("ru_RU")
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
