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

class SignPage extends StatefulWidget {
  const SignPage({super.key});

  @override
  State<SignPage> createState() => _SignPageState();
}

class _SignPageState extends State<SignPage> {
  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController email = TextEditingController();

  UserProvider get userProvider => context.read<UserProvider>();
  String? selectedLanguage;

  bool validateUserInputs() {
    if (name.text.isEmpty || email.text.isEmpty || phone.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please fill all the fields",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return false;
    }
    return true;
  }

  void handleEmailVerification() async {
    if (!validateUserInputs()) return;

    FocusScope.of(context).unfocus();
    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await userProvider.signUpsendOtpRequest(
            mobileNo: phone.text,
            name: name.text,
            email: email.text,
          );
        },
        afterComplete: (resp) async {
          if (resp!.status) {
            AppDialogue.toast(resp.message!);
            showOtpBottomSheet();
          } else {
            AppDialogue.toast(resp.message!);
          }
        },
      );
    } on Exception catch (e) {
      ExceptionHandler.showMessage(context, e);
    }
  }

  void handleVerifyOtp(String otp) async {
    FocusScope.of(context).unfocus();
    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await userProvider.userRegister(
            mobileNo: phone.text,
            name: name.text,
            email: email.text,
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

  void showOtpBottomSheet() {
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
                  onTap: () {
                    Navigator.pop(context);
                    handleVerifyOtp(otpController.text);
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
                          'Register',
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
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> getData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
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
      backgroundColor: AppColor.whiteColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenHeight * 0.1),
              Align(
                alignment: Alignment.center,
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
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                LanguageHelper.getTranslatedText(
                  'SignInPrompt',
                  selectedLanguage,
                ),
                style: Styles.textStyleMedium(
                  context,
                  color: AppColor.mainTextColor,
                ),
              ),
              SizedBox(height: screenHeight * 0.05),

              buildFormInput(
                labelKey: 'NameLabel',
                hintKey: 'NameHint',
                icon: Icons.person,
                controller: name,
                selectedLanguage: selectedLanguage,
              ),
              buildFormInput(
                labelKey: 'EmailLabel',
                hintKey: 'EmailHint',
                icon: Icons.email,
                controller: email,
                selectedLanguage: selectedLanguage,
              ),
              buildFormInput(
                labelKey: 'PhoneLabel',
                hintKey: 'PhoneHint',
                icon: Icons.phone,
                controller: phone,
                selectedLanguage: selectedLanguage,
              ),

              SizedBox(height: screenHeight * 0.05),
              GestureDetector(
                onTap: handleEmailVerification,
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
                        'Verify',
                        selectedLanguage,
                      ),
                      style: Styles.textStyleLarge(
                        context,
                        color: AppColor.mainTextColor,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: screenHeight * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildFormInput({
    required String labelKey,
    required String hintKey,
    required IconData icon,
    required TextEditingController controller,
    required String? selectedLanguage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LanguageHelper.getTranslatedText(labelKey, selectedLanguage),
          style: Styles.textStyleMedium(context),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: Styles.textStyleMedium(context),
          keyboardType: hintKey.contains("Phone") || hintKey.contains("number")
              ? TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            hintText: LanguageHelper.getTranslatedText(
              hintKey,
              selectedLanguage,
            ),
            prefixIcon: Icon(icon),
            hintStyle: Styles.textStyleSmall(
              context,
              color: AppColor.hintTextColor,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.green.shade400),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
