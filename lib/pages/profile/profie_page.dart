import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/profile/widget/animation.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  String token = '';
  String selectedLanguage = '';
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  GetProvider get getProvider => context.read<GetProvider>();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<void> getData() async {
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    SharedPreferences perfs = await SharedPreferences.getInstance();
    selectedLanguage = perfs.getString(AppConstants.language) ?? 'English';
    setState(() {
      getProvider.isLoading = true;
    });
    await getProvider.fetchUserProfile(token);
    await getProvider.fetchOverViewDashboard(token);
    setState(() {
      getProvider.isLoading = false;
    });
  }

  Future<void> showLanguageDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Select Language',
            style: Styles.textStyleLarge(context),
            textScaler: TextScaler.linear(1),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.language, // globe icon for English
                  color: Colors.blue,
                ),
                title: Text(
                  'English',
                  style: Styles.textStyleMedium(
                    context,
                    color: AppColor.mainTextColor,
                  ),
                  textScaler: TextScaler.linear(1),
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
                  textScaler: TextScaler.linear(1),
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
      selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
    });
  }

  @override
  void initState() {
    super.initState();
    getData();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    final profile = getProvider.profile.isNotEmpty
        ? getProvider.profile.first
        : null;

    final dashboard = getProvider.overviewDashboard.isNotEmpty
        ? getProvider.overviewDashboard.first
        : null;
    return Scaffold(
      backgroundColor: Colors.white,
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
          : Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(seconds: 3),
                  curve: Curves.easeInOut,
                  height: 240,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColor.mainTextColor,
                        AppColor.mainTextColor.withValues(alpha: 0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(40),
                    ),
                  ),
                ),

                /// Content
                SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),

                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Hero(
                                    tag: "profile-pic",
                                    child: GestureDetector(
                                      onTap: () {},
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(50),
                                        child: Container(
                                          width: 100,
                                          height: 100,
                                          color: Colors.grey.shade200,
                                          child:
                                              getProvider.profile.isNotEmpty &&
                                                  getProvider
                                                      .profile
                                                      .first
                                                      .profileImage
                                                      .isNotEmpty
                                              ? Image.network(
                                                  "${AppConstants.baseImageUrl}/${getProvider.profile.first.profileImage}",
                                                  fit: BoxFit.cover,
                                                )
                                              : const Icon(
                                                  Icons.person,
                                                  size: 60,
                                                  color: Colors.grey,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  Text(
                                    profile?.name ?? "-",
                                    style: Styles.textStyleLarge(
                                      context,
                                      color: AppColor.mainTextColor,
                                    ),
                                    textScaler: TextScaler.linear(1),
                                  ),

                                  const SizedBox(height: 3),

                                  Text(
                                    profile?.email ?? "-",
                                    style: Styles.textStyleExtraSmall(
                                      context,
                                      color: Colors.grey,
                                    ),
                                    textScaler: TextScaler.linear(1),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    profile?.mobile ?? "-",
                                    style: Styles.textStyleExtraSmall(
                                      context,
                                      color: Colors.grey,
                                    ),
                                    textScaler: TextScaler.linear(1),
                                  ),

                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      _buildStat(
                                        LanguageHelper.getTranslatedText(
                                          "Tickets",
                                          selectedLanguage,
                                        ),

                                        dashboard?.totalComplaints ?? "0",
                                      ),
                                      _buildStat(
                                        LanguageHelper.getTranslatedText(
                                          "Resolved",
                                          selectedLanguage,
                                        ),
                                        dashboard?.solutionProvided ?? "0",
                                      ),
                                      _buildStat(
                                        LanguageHelper.getTranslatedText(
                                          "Pending",
                                          selectedLanguage,
                                        ),
                                        dashboard?.inProgressList ?? "0",
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 20),

                                  ElevatedButton(
                                    onPressed: () {
                                      AppRouteName.editProfilePage.push(
                                        context,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColor.mainTextColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 28,
                                        vertical: 14,
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      LanguageHelper.getTranslatedText(
                                        "Edit Profile",
                                        selectedLanguage,
                                      ),
                                      style: Styles.textStyleSmall(
                                        context,
                                        color: Colors.white,
                                      ),
                                      textScaler: TextScaler.linear(1),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        _buildAnimatedTile(
                          icon: Icons.headphones_outlined,
                          title: LanguageHelper.getTranslatedText(
                            "Your Tickets",
                            selectedLanguage,
                          ),
                          delay: 0,
                          onTap: () =>
                              AppRouteName.appPage.push(context, args: 1),
                        ),
                        _buildAnimatedTile(
                          icon: Icons.settings_outlined,
                          title: LanguageHelper.getTranslatedText(
                            "Settings",
                            selectedLanguage,
                          ),
                          delay: 100,
                          onTap: () async {
                            showLanguageDialog(context);
                          },
                        ),
                        _buildAnimatedTile(
                          icon: Icons.gavel_outlined,
                          title: LanguageHelper.getTranslatedText(
                            "Rules & Regulation",
                            selectedLanguage,
                          ),
                          delay: 100,
                          onTap: () async {
                            final url = Uri.parse(
                              "${AppConstants.baseImgURL}/rules&regulations.php",
                            );

                            if (await canLaunchUrl(url)) {
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            } else {
                              throw 'Could not launch $url';
                            }
                          },
                        ),

                        _buildAnimatedTile(
                          icon: Icons.description_outlined,
                          title: LanguageHelper.getTranslatedText(
                            "Terms & Condition",
                            selectedLanguage,
                          ),
                          delay: 200,
                          onTap: () async {
                            final url = Uri.parse(
                              "${AppConstants.baseImgURL}/Terms&conditions.php",
                            );

                            if (await canLaunchUrl(url)) {
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            } else {
                              throw 'Could not launch $url';
                            }
                          },
                        ),

                        _buildAnimatedTile(
                          icon: Icons.help_outline_outlined,
                          title: LanguageHelper.getTranslatedText(
                            "Help",
                            selectedLanguage,
                          ),
                          delay: 200,
                          onTap: () async {
                            final url = Uri.parse(
                              "${AppConstants.baseImgURL}/help.php",
                            );

                            if (await canLaunchUrl(url)) {
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            } else {
                              throw 'Could not launch $url';
                            }
                          },
                        ),

                        _buildAnimatedTile(
                          icon: Icons.privacy_tip_outlined,
                          title: LanguageHelper.getTranslatedText(
                            "Privacy Policy",
                            selectedLanguage,
                          ),
                          delay: 200,
                          onTap: () async {
                            final url = Uri.parse(
                              "${AppConstants.baseImgURL}/privacypolicy.php",
                            );

                            if (await canLaunchUrl(url)) {
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            } else {
                              throw 'Could not launch $url';
                            }
                          },
                        ),

                        _buildAnimatedTile(
                          icon: Icons.logout_rounded,
                          title: LanguageHelper.getTranslatedText(
                            "Logout",
                            selectedLanguage,
                          ),
                          delay: 300,
                          onTap: () async {
                            await secureStorage.delete(key: AppConstants.token);
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            await prefs.clear();
                            if (!context.mounted) return;
                            await AppRouteName.loginPage.pushAndRemoveUntil(
                              context,
                              (route) => false,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Styles.textStyleExtraLarge(
            context,
            color: AppColor.mainTextColor,
          ),
          textScaler: TextScaler.linear(1),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Styles.textStyleExtraSmall(
            context,
            color: AppColor.hintTextColor,
          ),
          textScaler: TextScaler.linear(1),
        ),
      ],
    );
  }

  Widget _buildAnimatedTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required int delay,
  }) {
    return StaggeredScaleIn(
      delay: Duration(milliseconds: delay),
      child: _buildGlassOptionTile(icon: icon, title: title, onTap: onTap),
    );
  }

  Widget _buildGlassOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.mainTextColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColor.mainTextColor, size: 24),
        ),
        title: Text(
          title,
          style: Styles.textStyleSmall(context),
          textScaler: TextScaler.linear(1),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 18,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
