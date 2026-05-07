import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/widgets/ongoing_widget.dart';
import 'package:government_handling/pages/widgets/overview/overview_card.dart';
import 'package:government_handling/pages/widgets/resolved_widget.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({super.key});

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  int myCurrentIndex = 0;
  String selectedLanguage = 'English';

  String token = '';
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getData();
    });
  }

  Future<void> getData() async {
    final getProvider = context.read<GetProvider>();
    try {
      final perfs = await SharedPreferences.getInstance();
      token = await secureStorage.read(key: AppConstants.token) ?? "";
      print('✅ All perfs data $perfs');
      print('✅ All token data $token');
      selectedLanguage = perfs.getString(AppConstants.language) ?? "English";
      getProvider.setLoading(true);
      await getProvider.fetchBanner();
      await getProvider.fetchUserProfile(token);
      await getProvider.fetchOverViewDashboard(token);
      getProvider.setLoading(false);
    } catch (e) {
      getProvider.setLoading(false);

      debugPrint("ERROR: $e");

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Something went wrong")));
      }
    }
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
                  AppRouteName.appPage.push(context, args: 0);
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
                  AppRouteName.appPage.push(context, args: 0);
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
  Widget build(BuildContext context) {
    final getProvider = context.watch<GetProvider>();
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    if (getProvider.isLoading) {
      return Center(
        child: SizedBox(
          height: screenHeight * 0.25,
          width: screenWidth * 0.9,
          child: Lottie.asset(
            ConstantLottieEffect.getLoading,
            repeat: true,
            animate: true,
          ),
        ),
      );
    }

    if (getProvider.profile.isEmpty || getProvider.overviewDashboard.isEmpty) {
      return Center(
        child: SizedBox(
          height: screenHeight * 0.25,
          width: screenWidth * 0.9,
          child: Lottie.asset(
            ConstantLottieEffect.getLoading,
            repeat: true,
            animate: true,
          ),
        ),
      );
    }

    final List<Map<String, dynamic>> reports = [
      {
        "title": LanguageHelper.getTranslatedText(
          "Total Grievance",
          selectedLanguage,
        ),
        "subTitle": getProvider.overviewDashboard.first.totalComplaints ?? "0",
        "icon": Icons.assignment,
        "color": Colors.blue,
        "progress": 1.0, // total is base reference
      },
      {
        "title": LanguageHelper.getTranslatedText(
          "Solutions Provided",
          selectedLanguage,
        ),
        "subTitle": getProvider.overviewDashboard.first.solutionProvided ?? "0",
        "icon": Icons.verified,
        "color": Colors.green,
        "progress":
            (int.parse(
              getProvider.overviewDashboard.first.solutionProvided ?? "0",
            ) /
            int.parse(
              getProvider.overviewDashboard.first.totalComplaints ?? "1",
            )),
      },
      {
        "title": LanguageHelper.getTranslatedText(
          "Moved Complaints",
          selectedLanguage,
        ),
        "subTitle": getProvider.overviewDashboard.first.movedList ?? "0",
        "icon": Icons.compare_arrows,
        "color": Colors.purple,
        "progress":
            (int.parse(getProvider.overviewDashboard.first.movedList ?? "0") /
            int.parse(
              getProvider.overviewDashboard.first.totalComplaints ?? "1",
            )),
      },
      {
        "title": LanguageHelper.getTranslatedText(
          "In Progress",
          selectedLanguage,
        ),
        "subTitle": getProvider.overviewDashboard.first.inProgressList ?? "0",
        "icon": Icons.timelapse,
        "color": Colors.orange,
        "progress":
            (int.parse(
              getProvider.overviewDashboard.first.inProgressList ?? "0",
            ) /
            int.parse(
              getProvider.overviewDashboard.first.totalComplaints ?? "1",
            )),
      },
    ];

    return Scaffold(
      backgroundColor: AppColor.whiteColor,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            AppRouteName.appPage.push(context, args: 2);
                          },
                          child: getProvider.profile.first.profileImage.isEmpty
                              ? CircleAvatar(
                                  radius: 25,
                                  backgroundColor: Colors.grey.shade200,
                                  child: const Icon(
                                    Icons.person,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                )
                              : CircleAvatar(
                                  radius: 25,
                                  backgroundColor: AppColor.mainTextColor
                                      .withAlpha(40),
                                  backgroundImage: NetworkImage(
                                    "${AppConstants.baseImageUrl}/${getProvider.profile.first.profileImage}",
                                  ),
                                  onBackgroundImageError: (_, __) {},
                                ),
                        ),

                        const SizedBox(width: 12),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getProvider.profile.first.name,
                              style: Styles.textStyleMedium(
                                context,
                                color: AppColor.blackColor,
                              ),
                              textScaler: TextScaler.linear(1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              getProvider.profile.first.mobile,
                              style: Styles.textStyleExtraSmall(
                                context,
                                color: AppColor.hintTextColor,
                              ),
                              textScaler: TextScaler.linear(1),
                            ),
                          ],
                        ),
                      ],
                    ),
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
                  ],
                ),
                SizedBox(height: screenHeight * 0.02),
                CarouselSlider(
                  options: CarouselOptions(
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 3),
                    autoPlayAnimationDuration: const Duration(
                      milliseconds: 800,
                    ),
                    autoPlayCurve: Curves.fastOutSlowIn,
                    pauseAutoPlayOnTouch: true,
                    height: screenHeight * 0.22,
                    viewportFraction: 1,
                    enlargeCenterPage: true,
                    aspectRatio: 16 / 9,
                    onPageChanged: (index, reason) {
                      setState(() {
                        myCurrentIndex = index;
                      });
                    },
                  ),
                  items: getProvider.banner.map((banner) {
                    final imageUrl =
                        "${AppConstants.baseImageUrl}/${banner.bannerImage}";

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imageUrl,
                        width: screenWidth * 0.9,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(
                              width: screenWidth * 0.9,
                              height: screenHeight * 0.25,
                              color: Colors.white,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                              child: Icon(
                                Icons.error,
                                color: Colors.red,
                                size: 50,
                              ),
                            ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 15),
                Align(
                  alignment: Alignment.center,
                  child: AnimatedSmoothIndicator(
                    activeIndex: myCurrentIndex,
                    count: getProvider.banner.length,
                    effect: WormEffect(
                      dotHeight: 8,
                      dotWidth: 8,
                      spacing: 5,
                      dotColor: const Color.fromARGB(255, 172, 171, 171),
                      activeDotColor: AppColor.mainTextColor,
                      paintStyle: PaintingStyle.fill,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),

                Text(
                  LanguageHelper.getTranslatedText(
                    'OverView',
                    selectedLanguage,
                  ).toUpperCase(),
                  style: Styles.textStyleLarge(context),
                  textScaler: TextScaler.linear(1),
                ),

                SizedBox(height: screenHeight * 0.02),
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: selectedLanguage == "English"
                        ? 0.9
                        : 0.83,
                  ),
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    return OverviewCard(
                      title: reports[index]['title'] ?? '',
                      conts: reports[index]['subTitle'] ?? '',
                      icon: reports[index]['icon'] as IconData,
                      progress: reports[index]['progress'] as double,
                      cardColor: reports[index]['color'] as Color,
                      index: index,
                      totalComplaints:
                          getProvider.overviewDashboard.first.totalComplaints,
                      onTap: () {
                        switch (index) {
                          case 0:
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OnGoingPage(page: "home"),
                              ),
                            );
                            break;
                          case 1:
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ResolvedPage(page: "home"),
                              ),
                            );
                            break;
                          case 2:
                            AppRouteName.statusPage.push(
                              context,
                              args: "Moved",
                            );
                            break;
                          case 3:
                            AppRouteName.statusPage.push(context, args: "New");
                            break;
                          default:
                            return;
                        }
                      },
                    );
                  },
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),

      floatingActionButton: Container(
        decoration: BoxDecoration(
          color: AppColor.mainTextColor.withAlpha(40),
          borderRadius: BorderRadius.circular(15),
        ),
        child: FloatingActionButton(
          onPressed: () {
            AppRouteName.personalInfo.push(context);
          },
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: const Icon(Icons.add, size: 25, color: AppColor.mainTextColor),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
