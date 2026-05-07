import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:government_handling/api_services/device_info.dart';
import 'package:government_handling/flavors.dart';
import 'package:jailbreak_root_detection/jailbreak_root_detection.dart';

class AppInitialize {
  static Future start() async {
    if (kReleaseMode) {
      debugPrint = (String? message, {int? wrapWidth}) {};
    }
    if (!F.sslPinningEnabled) {
      HttpOverrides.global = MyHttpOverrides();
    }

    WidgetsFlutterBinding.ensureInitialized();

  
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    await DeviceInfoServices.getDeviceInfo();

    bool isRooted = await JailbreakRootDetection.instance.isJailBroken;

    return isRooted; 
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
