import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class TicketInfoPage extends StatefulWidget {
  final String complaintId;
  const TicketInfoPage({super.key, required this.complaintId});

  @override
  State<TicketInfoPage> createState() => _TicketInfoPageState();
}

class _TicketInfoPageState extends State<TicketInfoPage> {
  GetProvider get getProvider => context.read<GetProvider>();

  String selectedLanguage = '';

  Future<void> getData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
    setState(() {
      getProvider.isLoading = true;
    });
    await getProvider.fetchComplaintTrack(widget.complaintId);
    setState(() {
      getProvider.isLoading = false;
    });
  }

  String formatDate(String rawDateTime) {
    final dt = DateTime.tryParse(rawDateTime);
    if (dt == null) return '';
    return DateFormat('EEEE, MMMM d, y').format(dt);
  }

  String formatTime(String rawDateTime) {
    final dt = DateTime.tryParse(rawDateTime);
    if (dt == null) return '';
    return DateFormat('hh:mm a').format(dt);
  }

  String formatTractDate(String dateString) {
    final date = DateTime.parse(dateString);
    return DateFormat('dd MMM').format(date);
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

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          LanguageHelper.getTranslatedText(
            "My Tickets Tracks",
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
          : getProvider.complaintTracking.isEmpty
          ? const Center(
              child: Text(
                'No ticket information available',
                style: TextStyle(color: AppColor.hintTextColor),
                textScaler: TextScaler.linear(1),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ticket Info Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppColor.mainTextColor,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        "Ticket Info",
                        selectedLanguage,
                      ),
                      style: Styles.textStyleMedium(
                        context,
                        color: AppColor.mainTextColor,
                      ),
                      textScaler: TextScaler.linear(1),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: const BoxDecoration(
                              color: AppColor.mainTextColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              getProvider.complaintTracking.first.username,
                              style: Styles.textStyleMedium(context),
                              textScaler: TextScaler.linear(1),
                            ),
                          ),
                          Text(
                            getProvider.complaintTracking.first.tokenId,
                            style: Styles.textStyleSmall(
                              context,
                              color: AppColor.hintTextColor,
                            ),
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _buildIconBox(Icons.calendar_today),
                          const SizedBox(width: 12),
                          Text(
                            formatDate(
                              getProvider.complaintTracking.first.dateTime,
                            ),
                            style: Styles.textStyleMedium(context),
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildIconBox(Icons.access_time),
                          const SizedBox(width: 12),
                          Text(
                            formatTime(
                              getProvider.complaintTracking.first.dateTime,
                            ),
                            style: Styles.textStyleMedium(context),
                            textScaler: TextScaler.linear(1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          LanguageHelper.getTranslatedText(
                            "Progress tracking",
                            selectedLanguage,
                          ),
                          style: Styles.textStyleMedium(context),
                          overflow: TextOverflow.ellipsis,
                          textScaler: TextScaler.linear(1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          LanguageHelper.getTranslatedText(
                            "Query Received",
                            selectedLanguage,
                          ),
                          style: Styles.textStyleExtraSmall(
                            context,
                            color: Colors.orange.shade600,
                          ),
                          textScaler: TextScaler.linear(1),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: Consumer<GetProvider>(
                    builder: (context, getProvider, child) {
                      final trackList =
                          getProvider.complaintTracking.first.track;

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: trackList.length,
                        itemBuilder: (context, index) {
                          final item = trackList[index];
                          return _buildTimelineItem(
                            date: formatTractDate(item.trackDate),
                            title: item.trackStatus,
                            description: item.trackResponse,
                            index: index,
                            totalCount: trackList.length,
                            link: item.trackLink,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildIconBox(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.grey, size: 20),
    );
  }

  Widget _buildTimelineItem({
    required String date,
    required String title,
    required String description,
    required int index,
    required int totalCount,
    required String link,
  }) {
    bool showConnectingLine = index != totalCount - 1 && totalCount > 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColor.mainTextColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.mainTextColor, width: 2),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 14),
            ),

            if (showConnectingLine)
              Container(
                width: 2,
                height: 80,
                color: AppColor.mainTextColor,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    date,
                    style: Styles.textStyleSmall(
                      context,
                      color: AppColor.hintTextColor,
                    ),
                    textScaler: TextScaler.linear(1),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    title,
                    style: Styles.textStyleMedium(context),
                    textScaler: TextScaler.linear(1),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "$description ",
                      style: Styles.textStyleSmall(
                        context,
                        color: AppColor.hintTextColor,
                      ),
                    ),
                    if (link.isNotEmpty)
                      TextSpan(
                        text: link,
                        style: Styles.textStyleSmall(
                          context,
                          color: Colors.blue,
                        ).copyWith(decoration: TextDecoration.underline),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            final Uri uri = Uri.parse(link);
                            if (!await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            )) {
                              throw 'Could not launch $link';
                            }
                          },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
