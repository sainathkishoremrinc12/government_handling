import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/model/complaint_model/complaint_tickect_model.dart';
import 'package:government_handling/pages/tickets_track/view_attachment.dart';
import 'package:government_handling/pages/widgets/dilogue/dilogue.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/provider/user_provider.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:government_handling/util/exception.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyTicketsPage extends StatefulWidget {
  final ComplaintTicketModel ticket;
  const MyTicketsPage({super.key, required this.ticket});

  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage> {
  TextEditingController feedback = TextEditingController();
  double _opacity = 1.0;
  late Timer _timer;
  String selectedLanguage = '';
  String token = '';
  bool showAll = false;
  UserProvider get userProvider => context.read<UserProvider>();
  GetProvider get getProvider => context.read<GetProvider>();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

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

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      getProvider.isLoading = true;
    });
    selectedLanguage = prefs.getString(AppConstants.language) ?? 'English';
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    await getProvider.fetchComplaintReview(widget.ticket.id);
    setState(() {
      getProvider.isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _startBlinking();
    _loadLanguage();
  }

  void _startBlinking() {
    _timer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      setState(() {
        _opacity = _opacity == 1.0 ? 0.2 : 1.0;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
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
          LanguageHelper.getTranslatedText("Ticket Info", selectedLanguage),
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
          : widget.ticket.id.isEmpty
          ? Center(
              child: Text(
                LanguageHelper.getTranslatedText(
                  "No Ticket Found",
                  selectedLanguage,
                ),
                style: Styles.textStyleMedium(context),
                textScaler: TextScaler.linear(1),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        Text(
                          LanguageHelper.getTranslatedText(
                            "Ticket Info",
                            selectedLanguage,
                          ),
                          style: Styles.textStyleLarge(
                            context,
                            color: AppColor.mainTextColor,
                          ),
                          textScaler: TextScaler.linear(1),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 2,
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          color: AppColor.mainTextColor,
                        ),
                      ],
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.white,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Icon(
                                  Icons.person,
                                  color: AppColor.hintTextColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                widget.ticket.username,
                                style: Styles.textStyleMedium(context),
                                textScaler: TextScaler.linear(1),
                              ),
                            ),
                            Text(
                              widget.ticket.tokenId,
                              style: Styles.textStyleExtraSmall(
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
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 20,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              formatDate(widget.ticket.dateTime),
                              style: Styles.textStyleMedium(context),
                              textScaler: TextScaler.linear(1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Icon(
                              Icons.access_time_outlined,
                              size: 20,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              formatTime(widget.ticket.dateTime),
                              style: Styles.textStyleMedium(context),
                              textScaler: TextScaler.linear(1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 500),
                          opacity: _opacity,
                          child: GestureDetector(
                            onTap: () {
                              AppRouteName.tickectInfoPage.push(
                                context,
                                args: widget.ticket.id,
                              );
                            },
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 20,
                                  color: AppColor.mainTextColor,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  LanguageHelper.getTranslatedText(
                                    "View History",
                                    selectedLanguage,
                                  ),
                                  style: Styles.textStyleMedium(
                                    context,
                                    color: AppColor.mainTextColor,
                                  ),
                                  textScaler: TextScaler.linear(1),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 12),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ViewAttachment(ticket: widget.ticket),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Icon(
                                Icons.attach_file,
                                size: 20,
                                color: AppColor.mainTextColor,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                LanguageHelper.getTranslatedText(
                                  "View Attachments",
                                  selectedLanguage,
                                ),
                                style: Styles.textStyleMedium(
                                  context,
                                  color: AppColor.mainTextColor,
                                ),
                                textScaler: TextScaler.linear(1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              LanguageHelper.getTranslatedText(
                                "Complaints Details",
                                selectedLanguage,
                              ),
                              style: Styles.textStyleMedium(
                                context,
                                color: AppColor.fillColor,
                              ),
                              textScaler: TextScaler.linear(1),
                            ),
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
                                widget.ticket.status,
                                style: Styles.textStyleSmall(
                                  context,
                                  color: Colors.orange.shade600,
                                ),
                                textScaler: TextScaler.linear(1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 2,
                          width: double.infinity,
                          color: AppColor.fillColor,
                        ),
                        const SizedBox(height: 20),

                        // Business Details
                        _buildDetailRow(
                          LanguageHelper.getTranslatedText(
                            "Business Name",
                            selectedLanguage,
                          ),
                          widget.ticket.businessName,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          LanguageHelper.getTranslatedText(
                            "Address",
                            selectedLanguage,
                          ),
                          widget.ticket.address,
                        ),
                        widget.ticket.taluk.isEmpty
                            ? SizedBox()
                            : const SizedBox(height: 16),
                        widget.ticket.taluk.isEmpty
                            ? SizedBox()
                            : _buildDetailRow(
                                LanguageHelper.getTranslatedText(
                                  "Taluk",
                                  selectedLanguage,
                                ),
                                widget.ticket.taluk,
                              ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          LanguageHelper.getTranslatedText(
                            "District",
                            selectedLanguage,
                          ),
                          widget.ticket.district,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          LanguageHelper.getTranslatedText(
                            "Pincode",
                            selectedLanguage,
                          ),
                          widget.ticket.pincode,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          LanguageHelper.getTranslatedText(
                            "Complaint On",
                            selectedLanguage,
                          ),
                          widget.ticket.type,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          LanguageHelper.getTranslatedText(
                            "Complaint Description",
                            selectedLanguage,
                          ),
                          widget.ticket.description,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Feedback Section
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LanguageHelper.getTranslatedText(
                            "Feedback",
                            selectedLanguage,
                          ),
                          style: Styles.textStyleMedium(context),
                          textScaler: TextScaler.linear(1),
                        ),
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  style: Styles.textStyleSmall(context),
                                  controller: feedback,
                                  maxLines: 5,
                                  minLines: 3,
                                  decoration: InputDecoration(
                                    hintText: LanguageHelper.getTranslatedText(
                                      'Write your feedback here...',
                                      selectedLanguage,
                                    ),
                                    hintStyle: Styles.textStyleSmall(context),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () async {
                                  if (feedback.text.isEmpty) {
                                    AppDialogue.toast(
                                      LanguageHelper.getTranslatedText(
                                        "Please enter your feedback",
                                        selectedLanguage,
                                      ),
                                    );
                                    return;
                                  }
                                  await addReviews();
                                },
                                icon: const Icon(
                                  Icons.send,
                                  color: AppColor.mainTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        "Feedbacks",
                        selectedLanguage,
                      ),
                      style: Styles.textStyleMedium(context),
                      textScaler: TextScaler.linear(1),
                    ),
                  ),

                  Consumer<GetProvider>(
                    builder: (context, getProvider, child) {
                      final reviews = getProvider.complaintReviews;

                      if (reviews.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              LanguageHelper.getTranslatedText(
                                "No Reviews Yet",
                                selectedLanguage,
                              ),
                              style: Styles.textStyleMedium(context).copyWith(
                                color: Colors.grey.shade500,
                                fontStyle: FontStyle.italic,
                              ),
                              textScaler: TextScaler.linear(1),
                            ),
                          ),
                        );
                      }

                      // If not showing all, limit to first 5 reviews
                      final displayedReviews = showAll
                          ? reviews
                          : reviews.take(5).toList();

                      return Column(
                        children: [
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displayedReviews.length,
                            separatorBuilder: (context, index) =>
                                Divider(color: Colors.grey.shade300, height: 1),
                            itemBuilder: (context, index) {
                              final review = displayedReviews[index];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  radius: 24,
                                  backgroundImage: NetworkImage(
                                    "${AppConstants.baseImageUrl}/${getProvider.profile.first.profileImage}",
                                  ),
                                ),
                                title: Text(
                                  getProvider.profile.first.name,
                                  style: Styles.textStyleMedium(
                                    context,
                                  ).copyWith(fontWeight: FontWeight.bold),
                                  textScaler: TextScaler.linear(1),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    review.complaintReview,
                                    style: Styles.textStyleSmall(
                                      context,
                                      color: AppColor.hintTextColor,
                                    ).copyWith(height: 1.3),
                                    textScaler: TextScaler.linear(1),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Show More / Show Less button
                          if (reviews.length > 5)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  showAll = !showAll;
                                });
                              },
                              child: Text(
                                showAll ? "Show Less" : "Show More",
                                style: Styles.textStyleSmall(
                                  context,
                                  color: AppColor.mainTextColor,
                                ),
                                textScaler: TextScaler.linear(1),
                              ),
                            ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Future<void> addReviews() async {
    FocusScope.of(context).unfocus();

    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await userProvider.addComplaintReview(
            token: token,
            complantId: widget.ticket.id,
            review: feedback.text,
          );
        },
        afterComplete: (resp) async {
          if (resp!.status) {
            feedback.clear();
            AppDialogue.toast(resp.message!);
          } else {
            AppDialogue.toast(resp.message!);
          }
          await getProvider.fetchComplaintReview(widget.ticket.id);
        },
      );
    } on Exception catch (e) {
      ExceptionHandler.showMessage(context, e);
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Styles.textStyleMedium(context),
          textScaler: TextScaler.linear(1),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Styles.textStyleSmall(context, color: AppColor.hintTextColor),
          textScaler: TextScaler.linear(1),
        ),
      ],
    );
  }
}
