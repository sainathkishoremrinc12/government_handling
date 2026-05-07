
import 'package:flutter/material.dart';
import 'package:government_handling/config/app_intialize.dart';
import 'app.dart';

Future<void> main() async {
  bool isRooted = await AppInitialize.start();
  runApp(MyApp(isRooted: isRooted));
}
