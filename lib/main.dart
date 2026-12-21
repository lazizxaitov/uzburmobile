import 'dart:io';
import 'package:flutter/material.dart';
import 'src/config/app_config.dart';

import 'src/app/uzbur_app.dart';

void main() {
  if (AppConfig.local) {
    HttpOverrides.global = _LoopbackOnly(Uri.parse(AppConfig.adminBaseUrl));
  }
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UzburApp());
}

class _LoopbackOnly extends HttpOverrides {
  _LoopbackOnly(this.origin);
  final Uri origin;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = (_) => 'DIRECT';
    client.connectionFactory = (uri, proxyHost, proxyPort) async {
      if (uri.scheme != origin.scheme ||
          uri.host != origin.host ||
          uri.port != origin.port) {
        throw StateError('External network disabled in local build');
      }
      return Socket.startConnect(InternetAddress.loopbackIPv4, origin.port);
    };
    return client;
  }
}
