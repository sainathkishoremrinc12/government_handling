import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/widgets/dilogue/dilogue.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/provider/user_provider.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:government_handling/util/exception.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  File? _imageFile;
  String token = '';
  String selectedLanguage = '';

  GetProvider get getProvider => context.read<GetProvider>();
  UserProvider get provider => context.read<UserProvider>();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<void> getData() async {
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    SharedPreferences perfs = await SharedPreferences.getInstance();
    selectedLanguage = perfs.getString(AppConstants.language) ?? "English";

    setState(() {
      getProvider.isLoading = true;
    });

    await getProvider.fetchUserProfile(token);

    setState(() {
      getProvider.isLoading = false;

      final profile = getProvider.profile.first;
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _mobileController.text = profile.mobile;
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await showModalBottomSheet<XFile?>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () async {
                final file = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                  maxWidth: 1080,
                );
                Navigator.pop(context, file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text("Gallery"),
              onTap: () async {
                final file = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                Navigator.pop(context, file);
              },
            ),
          ],
        ),
      ),
    );

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _submit() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    print('name: $name, email: $email, mobile: $mobile,image: $_imageFile');

    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await provider.updateUserProfile(
            name: name,
            email: email,
            mobileNo: mobile,
            token: token,
            userImage: _imageFile,
          );
        },
        afterComplete: (resp) async {
          if (resp != null && resp.status) {
            AppDialogue.toast(resp.message ?? "Profile updated");
            AppRouteName.appPage.pushAndRemoveUntil(
              context,
              args: 2,
              (route) => false,
            );
          } else {
            AppDialogue.toast(resp?.message ?? "Update failed");
          }
        },
      );
    } on Exception catch (e) {
      ExceptionHandler.showMessage(context, e);
    }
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
    final profile = getProvider.profile.isNotEmpty
        ? getProvider.profile.first
        : null;
    final profileImageUrl =
        "${AppConstants.baseImageUrl}/${profile?.profileImage ?? ""}";

    return Scaffold(
      appBar: AppBar(
        title: Text(
          LanguageHelper.getTranslatedText('Edit Profile', selectedLanguage),
          style: Styles.textStyleMedium(context),
          textScaler: TextScaler.linear(1),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: getProvider.isLoading
          ? Center(
              child: SizedBox(
                height: screenHeight * 0.25,
                width: screenWidth * 0.9,
                child: Lottie.asset(
                  ConstantLottieEffect.getLoading,
                  repeat: true,
                  animate: true,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.grey[300],
                        backgroundImage: _imageFile != null
                            ? FileImage(_imageFile!)
                            : (profile?.profileImage.isNotEmpty ?? false)
                            ? NetworkImage(profileImageUrl) as ImageProvider
                            : null,
                        child:
                            _imageFile == null &&
                                (profile?.profileImage.isEmpty ?? true)
                            ? const Icon(
                                Icons.person,
                                size: 55,
                                color: Colors.white,
                              )
                            : null,
                      ),

                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColor.mainTextColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  buildFormInput(
                    label: LanguageHelper.getTranslatedText(
                      "NameLabel",
                      selectedLanguage,
                    ),
                    hintText: LanguageHelper.getTranslatedText(
                      "NameHint",
                      selectedLanguage,
                    ),
                    icon: Icons.person,
                    controller: _nameController,
                  ),
                  buildFormInput(
                    label: LanguageHelper.getTranslatedText(
                      "EmailLabel",
                      selectedLanguage,
                    ),
                    hintText: LanguageHelper.getTranslatedText(
                      "EmailHint",
                      selectedLanguage,
                    ),
                    icon: Icons.email,
                    controller: _emailController,
                  ),
                  buildFormInput(
                    label: LanguageHelper.getTranslatedText(
                      "PhoneLabel",
                      selectedLanguage,
                    ),
                    hintText: LanguageHelper.getTranslatedText(
                      "PhoneHint",
                      selectedLanguage,
                    ),
                    icon: Icons.phone,
                    controller: _mobileController,
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.mainTextColor,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        "Update Profile",
                        selectedLanguage,
                      ),
                      style: Styles.textStyleMedium(
                        context,
                        color: AppColor.whiteColor,
                      ),
                      textScaler: TextScaler.linear(1),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildFormInput({
    required String label,
    required String hintText,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Styles.textStyleMedium(context),
          textScaler: TextScaler.linear(1),
        ),
        const SizedBox(height: 8),
        TextField(
          style: Styles.textStyleSmall(context, color: AppColor.blackColor),
          controller: controller,
          keyboardType: hintText.contains("Your number")
              ? TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(icon),
            hintStyle: TextStyle(color: Colors.grey[400]),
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
