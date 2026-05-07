import 'package:government_handling/flavors.dart';
import 'main.dart' as runner;

Future<void> main() async {
  F.appFlavor = Flavor.prod;
  F.sslPinningEnabled = false;
  runner.main();
}