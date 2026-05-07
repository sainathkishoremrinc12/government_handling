import 'package:flutter/material.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/widgets/ongoing_widget.dart';
import 'package:government_handling/pages/widgets/resolved_widget.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TicketsMainPage extends StatefulWidget {
  const TicketsMainPage({super.key});

  @override
  State<TicketsMainPage> createState() => _TicketsMainPageState();
}

class _TicketsMainPageState extends State<TicketsMainPage> {
  int _currentIndex = 0;
  String selectedLanguage = '';

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentIndex = 0;
                        });
                      },
                      child: Column(
                        children: [
                          Text(
                            LanguageHelper.getTranslatedText(
                              "On Going",
                              selectedLanguage,
                            ),
                            style: Styles.textStyleSmall(
                              context,
                              color: _currentIndex == 0
                                  ? AppColor.mainTextColor
                                  : Colors.black,
                            ),
                            textScaler: TextScaler.linear(1),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 2,
                            color: _currentIndex == 0
                                ? AppColor.mainTextColor
                                : Colors.transparent,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentIndex = 1;
                        });
                      },
                      child: Column(
                        children: [
                          Text(
                            LanguageHelper.getTranslatedText(
                              "Resolved",
                              selectedLanguage,
                            ),
                            style: Styles.textStyleSmall(
                              context,
                              color: _currentIndex == 1
                                  ? AppColor.mainTextColor
                                  : Colors.black,
                            ),
                            textScaler: TextScaler.linear(1),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 2,
                            color: _currentIndex == 1
                                ? AppColor.mainTextColor
                                : Colors.transparent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 🔁 Page Rebuild Happens Here
            Expanded(
              child: _currentIndex == 0
                  ? const OnGoingPage(
                      key: ValueKey('ongoing'),
                      page: "Tickects",
                    )
                  : const ResolvedPage(
                      key: ValueKey('resolved'),
                      page: "Tickects",
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
