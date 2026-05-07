import 'package:flutter/material.dart';
import 'package:government_handling/api_services/api_error_handdler.dart';
import 'package:government_handling/config/app_theme.dart';
import 'package:government_handling/flavours.dart';
import 'package:government_handling/pages/splash_screen.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/provider/user_provider.dart';
import 'package:government_handling/route_genarator.dart';

import 'package:provider/provider.dart';
import 'package:device_preview/device_preview.dart';

ValueNotifier<bool> isDevicePreviewEnabled = ValueNotifier<bool>(false);

class MyApp extends StatefulWidget {
  final bool isRooted;
  const MyApp({super.key, required this.isRooted});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    if (widget.isRooted) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Text(
              "Your device appears to be rooted.\nFor security reasons, this app cannot run.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      );
    }
    return ValueListenableBuilder(
      valueListenable: isDevicePreviewEnabled,
      builder: (context, value, __) {
        return AppThemeData(
          data: AppThemes(ThemeMode.light).customTheme,
          child: DevicePreview(
            enabled: F.appFlavor != Flavor.prod ? value : false,
            builder: (context) {
              return MultiProvider(
                providers: [
                  ChangeNotifierProvider(create: (ctx) => UserProvider()),
                  ChangeNotifierProvider(create: (ctx) => GetProvider()),
                ],
                child: MaterialApp(
                  navigatorKey: ApiErrorHandler.navigatorKey,
                  localizationsDelegates: const [],
                  builder: (BuildContext context, Widget? child) {
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: MediaQuery.of(context).textScaler.clamp(
                          minScaleFactor: 0.5,
                          maxScaleFactor: 1.5,
                        ),
                      ),
                      child: child!,
                    );
                  },
                  // useInheritedMediaQuery: true,
                  onGenerateRoute: RouteGenerator.generateRoute,
                  title: F.title,
                  debugShowCheckedModeBanner: false,
                  theme: AppThemes(ThemeMode.light).theme,
                  darkTheme: AppThemes(ThemeMode.dark).theme,
                  themeMode: ThemeMode.light,
                  home: SplashScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
