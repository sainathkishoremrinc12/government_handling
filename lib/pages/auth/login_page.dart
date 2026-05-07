import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/widgets/dilogue/dilogue.dart';
import 'package:government_handling/provider/user_provider.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:government_handling/util/exception.dart';

import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController loginController = TextEditingController();
  UserProvider get userProvider => context.read<UserProvider>();
  String? selectedLanguage;

  void showOtpBottomSheet() async {
    final screenWidth = MediaQuery.of(context).size.width;
    final TextEditingController otpController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LanguageHelper.getTranslatedText(
                    'EnterOTP',
                    selectedLanguage,
                  ),
                  style: Styles.textStyleLarge(context),
                ),
                const SizedBox(height: 20),
                Pinput(
                  controller: otpController,
                  length: 4,
                  defaultPinTheme: PinTheme(
                    width: 60,
                    height: 60,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: () async {
                    await handleVerifyOtp(otpController.text);
                  },
                  child: Container(
                    height: 50,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      color: AppColor.mainTextColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        LanguageHelper.getTranslatedText(
                          'Login',
                          selectedLanguage,
                        ),
                        style: Styles.textStyleLarge(
                          context,
                          color: AppColor.fillColor,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () async {
                      handleEmailVerification("Resend OTP");
                    },
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        'Resend OTP',
                        selectedLanguage,
                      ),
                      style: Styles.textStyleSmall(
                        context,
                        color: AppColor.mainTextColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool validateUserInputs() {
    if (loginController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: LanguageHelper.getTranslatedText(
          'PleaseFillEmail or Mobile Number',
          selectedLanguage,
        ),
        backgroundColor: const Color.fromRGBO(244, 67, 54, 1),
        textColor: Colors.white,
      );
      return false;
    }
    return true;
  }

  void handleEmailVerification(String value) async {
    if (!validateUserInputs()) return;

    FocusScope.of(context).unfocus();
    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await userProvider.userLogin(email: loginController.text);
        },
        afterComplete: (resp) async {
          if (!context.mounted) return;
          if (resp!.status) {
            AppDialogue.toast(resp.message!);
            resp.message == "OTP sent successfully"
                ? value == 'login'
                      ? showOtpBottomSheet()
                      : null
                : AppRouteName.signUpPage.push(context);
          } else {
            AppDialogue.toast(resp.message!);
          }
        },
      );
    } on Exception catch (e) {
      ExceptionHandler.showMessage(context, e);
    }
  }

  Future<void> handleVerifyOtp(String otp) async {
    FocusScope.of(context).unfocus();

    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await userProvider.verifyOtp(
            email: loginController.text,
            otp: otp,
          );
        },
        afterComplete: (resp) async {
          if (resp!.status) {
            AppDialogue.toast(resp.message!);
            AppRouteName.appPage.pushAndRemoveUntil(
              context,
              args: 0,
              (route) => false,
            );
          } else {
            AppDialogue.toast(resp.message!);
          }
        },
      );
    } on Exception catch (e) {
      ExceptionHandler.showMessage(context, e);
    }
  }

  Future<void> showLanguageDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Language', style: Styles.textStyleLarge(context)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'English',
                  style: Styles.textStyleMedium(
                    context,
                    color: AppColor.mainTextColor,
                  ),
                ),
                onTap: () async {
                  await prefs.setString(AppConstants.language, 'English');
                  await _loadLanguage();
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: Text(
                  'தமிழ்',
                  style: Styles.textStyleMedium(
                    context,
                    color: AppColor.mainTextColor,
                  ),
                ),
                onTap: () async {
                  await prefs.setString('selected_language', 'தமிழ்');
                  await _loadLanguage();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
    });
  }

  @override
  void initState() {
    super.initState();
    showLanguageDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey[300]!),
    );
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenHeight * 0.1),

              Align(
                alignment: AlignmentGeometry.center,
                child: Container(
                  height: screenHeight * 0.1,
                  width: screenWidth * 0.25,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(ConstantImage.governmentLogo),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              SizedBox(height: screenHeight * 0.01),
              Align(
                alignment: Alignment.center,
                child: Text(
                  LanguageHelper.getTranslatedText(
                    'DepartmentName',
                    selectedLanguage,
                  ),
                  style: Styles.textStyleExtraLarge(
                    context,
                    color: AppColor.blackColor,
                  ).copyWith(fontSize: 17),
                  textScaler: TextScaler.linear(1),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: screenHeight * 0.1),
              Text(
                LanguageHelper.getTranslatedText(
                  'SignInPrompt',
                  selectedLanguage,
                ),
                style: Styles.textStyleMedium(
                  context,
                  color: AppColor.mainTextColor,
                ),
                textScaler: TextScaler.linear(1),
              ),

              SizedBox(height: screenHeight * 0.05),

              TextField(
                style: Styles.textStyleMedium(context),
                controller: loginController,
                decoration: InputDecoration(
                  hintText: LanguageHelper.getTranslatedText(
                    'EnterEmailOrMobile',
                    selectedLanguage,
                  ),
                  prefixIcon: const Icon(Icons.person),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                keyboardType: TextInputType.text,
              ),

              SizedBox(height: screenHeight * 0.05),
              InkWell(
                onTap: () {
                  handleEmailVerification("login");
                },
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  height: 55,
                  width: screenWidth,
                  decoration: BoxDecoration(
                    color: AppColor.fillColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        'Login',
                        selectedLanguage,
                      ),
                      style: Styles.textStyleLarge(
                        context,
                        color: AppColor.fillColor,
                      ),
                      textScaler: TextScaler.linear(1),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10),

              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    AppRouteName.signUpPage.push(context);
                  },
                  child: Text(
                    LanguageHelper.getTranslatedText(
                      'SignUp',
                      selectedLanguage,
                    ),
                    style: Styles.textStyleSmall(
                      context,
                      color: AppColor.mainTextColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
