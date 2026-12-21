package com.uzbur.app

import android.app.Application
import com.yandex.mapkit.MapKitFactory

class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        // MapKit is configured before Flutter starts. Read the same saved locale.
        val saved = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            .getString("flutter.app.locale", null)
        val locales = resources.configuration.locales
        val language = saved?.takeIf { it == "uz" || it == "ru" }
            ?: (0 until locales.size()).map { locales[it].language }
                .firstOrNull { it == "uz" || it == "ru" }
        MapKitFactory.setLocale(if (language == "uz") "uz_UZ" else "ru_RU")
        MapKitFactory.setApiKey("34707a56-e9c9-4d59-baab-d54e3aaa1a83")
    }
}
