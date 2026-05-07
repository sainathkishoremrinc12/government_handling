import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String token = '';
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<void> getData() async {
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    Future.delayed(const Duration(seconds: 1), () async {
      token.isNotEmpty
          ? AppRouteName.appPage.pushAndRemoveUntil(
              context,
              (route) => false,
              args: 0,
            )
          : AppRouteName.loginPage.pushAndRemoveUntil(
              context,
              (route) => false,
            );
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      backgroundColor: AppColor.whiteColor,
      body: Column(
        children: [
          SizedBox(height: screenHeight * 0.2),
          Align(
            alignment: Alignment.center,
            child: Container(
              height: screenHeight * 0.2,
              width: screenWidth * 0.7,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(ConstantImage.gov),
                  // image: AssetImage(ConstantImage.governmentLogo),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          Text(
            AppConstants.appName,
            style: Styles.textStyleExtraLargeBold(
              context,
              color: AppColor.blackColor,
            ),
            textScaler: TextScaler.linear(1),
          ),
          Text(
            'Handled By Govt Of TamilNadu ',
            style: Styles.textStyleSmall(
              context,
              color: AppColor.blackColor,
            ).copyWith(fontSize: 10),
            textScaler: TextScaler.linear(1),
          ),
        ],
      ),
    );
  }
}
