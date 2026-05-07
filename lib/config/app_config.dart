import 'package:government_handling/flavors.dart';
import 'package:government_handling/util/app_constant.dart';

class AppConfig {
  static const AppConfig instance = AppConfig();
  const AppConfig();
  String get baseUrl {
    switch (F.appFlavor) {
      // case null:
      //   return 'https://ajay3.com/govt/govt/admin/api_function/api_function.php';
      case Flavor.dev:
        return '${AppConstants.baseURL}/api_function.php';
      case Flavor.prod:
        return '${AppConstants.baseURL}/api_function.php';
      case Flavor.demo:
        return '${AppConstants.baseURL}/api_function.php';
    }
  }
}
