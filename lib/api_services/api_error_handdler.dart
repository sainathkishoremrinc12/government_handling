import 'package:flutter/material.dart';
import 'package:government_handling/pages/widgets/dilogue/dilogue.dart';
import 'package:government_handling/route_genarator.dart';

class ApiErrorHandler {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void handleStatusCode(int statusCode) async {
    if (statusCode == 401) {
      AppDialogue.toast(
        "Unauthorized Access Your session has expired. Please log in again.",
      );
      await AppRouteName.loginPage.pushAndRemoveUntil(
        navigatorKey.currentContext!,
        (route) => false,
      );
    }
  }
}
