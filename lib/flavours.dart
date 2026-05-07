enum Flavor { dev, prod, demo }

class F {
  static Flavor? appFlavor;
  static bool sslPinningEnabled = false;

  static String get name => appFlavor?.name ?? '';

  static String get title {
    switch (appFlavor) {
      case Flavor.dev:
        return 'Grievance Handling Dev${sslPinningEnabled ? " (SSL)" : ""}';
      case Flavor.prod:
        return 'Grievance Handling${sslPinningEnabled ? " (SSL)" : ""}';
      case Flavor.demo:
        return 'Grievance Handling Demo${sslPinningEnabled ? " (SSL)" : ""}';
      default:
        return 'Grievance Handling';
    }
  }
}
