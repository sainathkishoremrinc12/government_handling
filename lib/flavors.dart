enum Flavor {
  dev,
  prod,
  demo,
}

class F {
  static Flavor? _appFlavor;

  static Flavor get appFlavor => _appFlavor ?? Flavor.prod;
  static set appFlavor(Flavor flavor) => _appFlavor = flavor;

  static String get name => appFlavor.name;
  static bool sslPinningEnabled = false;

  static String get title {
    switch (appFlavor) {
      case Flavor.dev:
        return 'TN NUGARVOR Dev${sslPinningEnabled ? " (SSL)" : ""}';
      case Flavor.prod:
        return 'TN NUGARVOR${sslPinningEnabled ? " (SSL)" : ""}';
      case Flavor.demo:
        return 'TN NUGARVOR Demo${sslPinningEnabled ? " (SSL)" : ""}';
    }
  }

}
