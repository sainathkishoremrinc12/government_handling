import 'package:government_handling/flavors.dart';
import 'main.dart' as runner;

Future<void> main() async {
  F.appFlavor = Flavor.dev;
  F.sslPinningEnabled = false;
  runner.main();
}
