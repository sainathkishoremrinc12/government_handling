import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/pages/over_view_page.dart';
import 'package:government_handling/pages/profile/profie_page.dart';
import 'package:government_handling/pages/tickets_track/track_app_page.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPage extends StatefulWidget {
  final int tabNumber;
  const AppPage({required this.tabNumber, super.key});

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  late int _currentIndex;
  late Widget _currentPage;
  DateTime? currentBackPressTime;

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
    _currentIndex = widget.tabNumber;
    _currentPage = _getPage(_currentIndex);
    _loadLanguage();
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return OverviewPage();
      case 1:
        return TicketsMainPage();
      case 2:
        return ProfilePage();

      default:
        return OverviewPage();
    }
  }

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      _currentPage = _getPage(index);
    });
  }

  Future<bool> _onWillPop() async {
    if (_currentIndex != 1 &&
        _currentIndex != 0 &&
        _currentIndex != 2 &&
        _currentIndex != 3) {
      setState(() {
        _currentIndex = 1;
        _currentPage = OverviewPage();
      });
      return Future.value(false);
    } else {
      DateTime now = DateTime.now();
      if (currentBackPressTime == null ||
          now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
        currentBackPressTime = now;
        Fluttertoast.showToast(msg: "Tap Again to Exit");
        return Future.value(false);
      }
      SystemChannels.platform.invokeMethod('SystemNavigator.pop');
      return Future.value(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _currentPage,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _selectTab,
          backgroundColor: Colors.white,
          selectedItemColor: AppColor.mainTextColor,
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: LanguageHelper.getTranslatedText(
                "OverView",
                selectedLanguage,
              ),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number),
              label: LanguageHelper.getTranslatedText(
                "My Ticket",
                selectedLanguage,
              ),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: LanguageHelper.getTranslatedText(
                "Profile",
                selectedLanguage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
