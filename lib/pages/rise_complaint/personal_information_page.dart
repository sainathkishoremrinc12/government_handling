import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/rise_complaint/complaint_information.dart';
import 'package:government_handling/pages/widgets/dilogue/dilogue.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import 'package:shared_preferences/shared_preferences.dart';

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState extends State<PersonalInformationPage> {
  late final TextEditingController _firstNameController =
      TextEditingController();
  late final TextEditingController _emailController = TextEditingController();
  late final TextEditingController _phoneController = TextEditingController();

  String? _selectedGender;

  String countryCode = '+91';
  String selectedLanguage = '';
  String token = '';
  GetProvider get getProvider => context.read<GetProvider>();

  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<void> getData() async {
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    SharedPreferences perfs = await SharedPreferences.getInstance();
    selectedLanguage = perfs.getString(AppConstants.language) ?? "English";

    setState(() {
      getProvider.isLoading = true;
    });
    await getProvider.fetchUserProfile(token);
    _firstNameController.text = getProvider.profile.first.name;

    _phoneController.text = getProvider.profile.first.mobile;
    _emailController.text = getProvider.profile.first.email;
    setState(() {
      getProvider.isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> showLanguageDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Language', style: Styles.textStyleLarge(context)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.language, color: Colors.blue),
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
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.translate, color: Colors.green),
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
                  Navigator.pop(context);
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
      getProvider.isLoading = true;
      selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
    });
    setState(() {
      getProvider.isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          LanguageHelper.getTranslatedText(
            'Personal Information',
            selectedLanguage,
          ),
          style: Styles.textStyleMedium(context),
          textScaler: TextScaler.linear(1),
        ),
        actions: [
          GestureDetector(
            onTap: () => showLanguageDialog(context),
            child: Center(
              child: Image.asset(
                ConstantImage.langIcon,
                height: 28,
                width: 28,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 12), // spacing at end
        ],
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.2,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.person_outline,
                            color: Colors.green[600],
                            size: 24,
                          ),
                        ),

                        Expanded(
                          child: Container(height: 2, color: Colors.green[100]),
                        ),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.info_outline,
                            color: Colors.black,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        'Personal Information',
                        selectedLanguage,
                      ),
                      style: Styles.textStyleLarge(context),
                      textScaler: TextScaler.linear(1),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    LanguageHelper.getTranslatedText(
                      'Personal Details',
                      selectedLanguage,
                    ),
                    style: Styles.textStyleMedium(context),
                    textScaler: TextScaler.linear(1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LanguageHelper.getTranslatedText(
                      'Note - Please Fill the Details As Per The ID Proof',
                      selectedLanguage,
                    ),
                    style: Styles.textStyleExtraSmall(
                      context,
                      color: Colors.orange[600] ?? Colors.orange,
                    ).copyWith(fontSize: 10),
                    textScaler: TextScaler.linear(1),
                  ),
                  const SizedBox(height: 20),
                  buildFormInput(
                    label: LanguageHelper.getTranslatedText(
                      'First name',
                      selectedLanguage,
                    ),
                    hintText: LanguageHelper.getTranslatedText(
                      'First name',
                      selectedLanguage,
                    ),
                    controller: _firstNameController,
                    isRequired: true,
                  ),

                  // buildFormInput(
                  //   label: LanguageHelper.getTranslatedText(
                  //     'Last name',
                  //     selectedLanguage,
                  //   ),
                  //   hintText: LanguageHelper.getTranslatedText(
                  //     'Last name',
                  //     selectedLanguage,
                  //   ),
                  //   controller: _lastNameController,
                  // ),
                  buildFormInput(
                    label: LanguageHelper.getTranslatedText(
                      'Gender',
                      selectedLanguage,
                    ),
                    hintText: 'Select option',
                    selectedValue: _selectedGender,
                    dropdownItems: ['Male', 'Female', 'Other'],
                    isRequired: true,
                    onChanged: (value) {
                      setState(() {
                        _selectedGender = value;
                      });
                    },
                  ),

                  Text(
                    LanguageHelper.getTranslatedText(
                      'Contact details',
                      selectedLanguage,
                    ),
                    style: Styles.textStyleLarge(
                      context,
                      color: AppColor.mainTextColor,
                    ),
                    textScaler: TextScaler.linear(1),
                  ),
                  const SizedBox(height: 20),

                  buildFormInput(
                    label: LanguageHelper.getTranslatedText(
                      'Contact email',
                      selectedLanguage,
                    ),
                    hintText: LanguageHelper.getTranslatedText(
                      'Your email',
                      selectedLanguage,
                    ),
                    controller: _emailController,
                    isRequired: true,
                  ),

                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '* ',
                          style: Styles.textStyleMedium(
                            context,
                          ).copyWith(color: Colors.red),
                        ),
                        TextSpan(
                          text: LanguageHelper.getTranslatedText(
                            'Contact phone',
                            selectedLanguage,
                          ),
                          style: Styles.textStyleMedium(context),
                        ),
                      ],
                    ),
                    textScaler: TextScaler.linear(1),
                  ),

                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsetsDirectional.symmetric(horizontal: 5),
                        width: 90,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            style: Styles.textStyleSmall(context),
                            isExpanded: true,
                            value: countryCode,
                            items: ['+91', '+1', '+44'].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(
                                  value,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  countryCode = newValue;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          style: Styles.textStyleSmall(context),
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.green[400]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        if (_firstNameController.text.isEmpty ||
                            // _lastNameController.text.isEmpty ||
                            _emailController.text.isEmpty ||
                            _phoneController.text.isEmpty ||
                            _selectedGender == null) {
                          AppDialogue.toast(
                            LanguageHelper.getTranslatedText(
                              "PleaseFillMandatoryFields",
                              selectedLanguage,
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ComplaintInformation(
                              firstNameController: _firstNameController,
                              // lastNameController: _lastNameController,
                              emailController: _emailController,
                              phoneController: _phoneController,
                              selectedGender: _selectedGender,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 15,
                        ),
                        width: screenWidth * 0.5,

                        decoration: BoxDecoration(
                          color: AppColor.mainTextColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          LanguageHelper.getTranslatedText(
                            "Next",
                            selectedLanguage,
                          ),
                          style: Styles.textStyleMedium(
                            context,
                            color: AppColor.mainTextColor,
                          ),
                          textAlign: TextAlign.center,
                          textScaler: TextScaler.linear(1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget buildFormInput({
    required String label,
    required String hintText,
    bool isRequired = false,
    TextEditingController? controller,
    String? selectedValue,
    List<String>? dropdownItems,
    ValueChanged<String?>? onChanged,
  }) {
    final isDropdown = hintText.toLowerCase().contains('select');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(text: label, style: Styles.textStyleMedium(context)),
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: Styles.textStyleMedium(
                    context,
                  ).copyWith(color: Colors.red),
                ),
            ],
          ),
          textScaler: TextScaler.linear(1),
        ),
        const SizedBox(height: 8),
        isDropdown
            ? DropdownButtonFormField<String>(
                style: Styles.textStyleSmall(context),

                initialValue: selectedValue,
                hint: Text(
                  hintText,
                  style: Styles.textStyleSmall(
                    context,
                    color: AppColor.hintTextColor,
                  ),
                  textScaler: TextScaler.linear(1),
                ),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.green[400]!),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                items: dropdownItems?.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: onChanged,
              )
            : TextField(
                controller: controller,
                style: Styles.textStyleSmall(context),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: Styles.textStyleSmall(
                    context,
                    color: AppColor.hintTextColor,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.green[400]!),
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
