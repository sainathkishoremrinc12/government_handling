import 'package:flutter/material.dart';
import 'package:government_handling/model/complaint_model/complaint_tickect_model.dart';
import 'package:government_handling/pages/app_page.dart';
import 'package:government_handling/pages/profile/edit_profile.dart';
import 'package:government_handling/pages/auth/login_page.dart';
import 'package:government_handling/pages/status/status_page.dart';
import 'package:government_handling/pages/tickets_track/tickect_info_page.dart';
import 'package:government_handling/pages/rise_complaint/personal_information_page.dart';
import 'package:government_handling/pages/auth/sign_page.dart';
import 'package:government_handling/pages/splash_screen.dart';
import 'package:government_handling/pages/tickets_track/tickect_track_page.dart';
import 'package:government_handling/pages/tickets_track/track_app_page.dart';

enum AppRouteName {
  loginPage('/login_page'),
  signUpPage('/sign_page'),
  appPage('/app_page'),
  personalInfo('/personal_information_page'),
  tickectMainPage('/track_app_page'),
  tickectInfoPage('/ticket_info_page'),
  myTickectPage('/my_tickects_page'),
  editProfilePage('/edit_profile'),
  statusPage('/status_page'),
  splashPage('/splash_screen');

  final String value;
  const AppRouteName(this.value);
}

extension AppRouteNameExt on AppRouteName {
  Future<T?> push<T extends Object?>(
    BuildContext context, {
    Object? args,
  }) async {
    return await Navigator.pushNamed<T>(context, value, arguments: args);
  }

  Future<T?> pushAndRemoveUntil<T extends Object?>(
    BuildContext context,
    bool Function(Route<dynamic>) predicate, {
    Object? args,
  }) async {
    return await Navigator.pushNamedAndRemoveUntil<T>(
      context,
      value,
      predicate,
      arguments: args,
    );
  }

  Future<T?> popAndPush<T extends Object?>(
    BuildContext context, {
    Object? args,
  }) async {
    return await Navigator.popAndPushNamed(context, value);
  }
}

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final name = AppRouteName.values
        .where((element) => element.value == settings.name)
        .firstOrNull;

    switch (name) {
      case AppRouteName.splashPage:
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case AppRouteName.loginPage:
        return MaterialPageRoute(builder: (_) => LoginPage());
      case AppRouteName.signUpPage:
        return MaterialPageRoute(builder: (_) => SignPage());
      case AppRouteName.appPage:
        return MaterialPageRoute(
          builder: (_) => AppPage(tabNumber: args as int),
        );
      case AppRouteName.personalInfo:
        return MaterialPageRoute(builder: (_) => PersonalInformationPage());

      case AppRouteName.tickectMainPage:
        return MaterialPageRoute(builder: (_) => TicketsMainPage());

      case AppRouteName.tickectInfoPage:
        return MaterialPageRoute(
          builder: (_) => TicketInfoPage(complaintId: args as String),
        );

      case AppRouteName.myTickectPage:
        if (args is ComplaintTicketModel) {
          return MaterialPageRoute(builder: (_) => MyTicketsPage(ticket: args));
        } else {
          // fallback or error route
          return _errorRoute("Invalid or missing ticket data");
        }
      case AppRouteName.editProfilePage:
        return MaterialPageRoute(builder: (_) => EditProfilePage());

      case AppRouteName.statusPage:
        return MaterialPageRoute(
          builder: (_) => StatusPage(status: args as String),
        );

      case null:
        return MaterialPageRoute(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: Text(
                  "Route Error",
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            );
          },
        );
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: Center(child: Text(message)),
      ),
    );
  }
}

class CustomScreenArgs<T extends ChangeNotifier, R extends Object?> {
  final T provider;
  final R data;

  CustomScreenArgs({required this.provider, required this.data});
}
