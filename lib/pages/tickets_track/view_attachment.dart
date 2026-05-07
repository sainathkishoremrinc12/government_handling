import 'package:flutter/material.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/model/complaint_model/complaint_tickect_model.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ViewAttachment extends StatefulWidget {
  final ComplaintTicketModel ticket;
  const ViewAttachment({super.key, required this.ticket});

  @override
  State<ViewAttachment> createState() => _ViewAttachmentState();
}

class _ViewAttachmentState extends State<ViewAttachment> {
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
    final aadharFront = widget.ticket.aadharFront;
    final aadharBack = widget.ticket.aadharBack;

    final List<AttachmentModel> attachments = widget.ticket.attachments;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          LanguageHelper.getTranslatedText(
            "View Attachments",
            selectedLanguage,
          ),
          style: Styles.textStyleMedium(context, color: AppColor.blackColor),
          textScaler: TextScaler.linear(1),
        ),
        backgroundColor: AppColor.whiteColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColor.blackColor),
          onPressed: () {
            Navigator.pop(context);
          },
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Aadhar Attachment Section
            _buildSectionTitle(
              LanguageHelper.getTranslatedText(
                "Relevant Attachment",
                selectedLanguage,
              ),
            ),
            const SizedBox(height: 12),
            _buildAadharAttachments(aadharFront, aadharBack, context),

            const SizedBox(height: 24),

            // Complaint Attachment Section
            _buildSectionTitle(
              LanguageHelper.getTranslatedText(
                "Complaint Attachment",
                selectedLanguage,
              ),
            ),
            const SizedBox(height: 12),
            _buildComplaintAttachments(attachments, context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.center,
      child: Text(
        title,
        style: Styles.textStyleMedium(context, color: AppColor.mainTextColor),
        textScaler: TextScaler.linear(1),
      ),
    );
  }

  Widget _buildAadharAttachments(
    String aadharFront,
    String aadharBack,
    BuildContext context,
  ) {
    return Column(
      children: [
        // Aadhar Front
        if (aadharFront.isNotEmpty) ...[
          _buildImageContainer(
            LanguageHelper.getTranslatedText("Attachment 1", selectedLanguage),
            "${AppConstants.baseImageUrl}/$aadharFront",
            context,
          ),
          const SizedBox(height: 15),
        ],

        // Aadhar Back
        if (aadharBack.isNotEmpty) ...[
          _buildImageContainer(
            LanguageHelper.getTranslatedText("Attachment 2", selectedLanguage),
            "${AppConstants.baseImageUrl}/$aadharBack",
            context,
          ),
        ],

        // Show message if no Aadhar attachments
        if (aadharFront.isEmpty && aadharBack.isEmpty)
          _buildNoAttachmentMessage('No Aadhar attachments available'),
      ],
    );
  }

  Widget _buildComplaintAttachments(
    List<AttachmentModel> attachments,
    BuildContext context,
  ) {
    if (attachments.isEmpty) {
      return _buildNoAttachmentMessage('No complaint attachments available');
    }

    return Column(
      children: attachments.asMap().entries.map((entry) {
        final index = entry.key;
        final attachment = entry.value;
        final url = "${AppConstants.baseImageUrl}/${attachment.filePath}";
        final label =
            '${LanguageHelper.getTranslatedText("Attachment", selectedLanguage)} ${index + 1}';

        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: _buildAttachmentContainer(label, url, context),
        );
      }).toList(),
    );
  }

  Widget _buildImageContainer(String label, String url, BuildContext context) {
    return GestureDetector(
      onTap: () => _viewImage(label, url, context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColor.mainTextColor.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.whiteColor),
        ),
        child: Row(
          children: [
            Icon(Icons.image, color: AppColor.mainTextColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: Styles.textStyleSmall(
                  context,
                  color: AppColor.mainTextColor,
                ),
                textScaler: TextScaler.linear(1),
              ),
            ),
            Icon(Icons.visibility, color: AppColor.mainTextColor),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentContainer(
    String label,
    String url,
    BuildContext context,
  ) {
    final ext = url.split('.').last.toLowerCase();
    IconData icon;
    String fileType;

    // Determine file type and icon
    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(ext)) {
      icon = Icons.image;
      fileType = 'Image';
    } else if (ext == 'pdf') {
      icon = Icons.picture_as_pdf;
      fileType = 'PDF';
    } else if (['doc', 'docx'].contains(ext)) {
      icon = Icons.description;
      fileType = 'Document';
    } else {
      icon = Icons.file_present;
      fileType = 'File';
    }

    return GestureDetector(
      onTap: () => _viewAttachment(label, url, context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColor.mainTextColor.withAlpha(20),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.whiteColor),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.mainTextColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Styles.textStyleSmall(
                      context,
                      color: AppColor.mainTextColor,
                    ),
                    textScaler: TextScaler.linear(1),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fileType,
                    style: Styles.textStyleSmall(
                      context,
                      color: AppColor.mainTextColor,
                    ),
                    textScaler: TextScaler.linear(1),
                  ),
                ],
              ),
            ),
            Icon(Icons.visibility, color: AppColor.mainTextColor),
          ],
        ),
      ),
    );
  }

  Widget _buildNoAttachmentMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Center(
        child: Text(
          message,
          style: Styles.textStyleSmall(context, color: AppColor.mainTextColor),
          textScaler: TextScaler.linear(1),
        ),
      ),
    );
  }

  void _viewImage(String label, String url, BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(
              label,
              style: Styles.textStyleMedium(
                context,
                color: AppColor.blackColor,
              ),
              textScaler: TextScaler.linear(1),
            ),
            backgroundColor: AppColor.whiteColor,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColor.blackColor),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(
                url,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 64, color: Colors.red),
                        SizedBox(height: 16),
                        Text('Failed to load image'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _viewAttachment(String label, String url, BuildContext context) {
    final ext = url.split('.').last.toLowerCase();

    // Handle images
    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(ext)) {
      _viewImage(label, url, context);
      return;
    }

    _viewInGoogleDocs(label, url, context);
  }

  void _viewInGoogleDocs(String label, String url, BuildContext context) {
    final String viewerUrl = 'https://docs.google.com/gview?embedded=true&url=';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(
              label,
              style: Styles.textStyleMedium(
                context,
                color: AppColor.blackColor,
              ),
              textScaler: TextScaler.linear(1),
            ),
            backgroundColor: AppColor.whiteColor,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColor.blackColor),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          body: WebViewViewer(url: '$viewerUrl$url'),
        ),
      ),
    );
  }
}

class WebViewViewer extends StatefulWidget {
  final String url;

  const WebViewViewer({super.key, required this.url});

  @override
  State<WebViewViewer> createState() => _WebViewViewerState();
}

class _WebViewViewerState extends State<WebViewViewer> {
  late WebViewController controller;
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              isLoading = true;
              hasError = false;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              isLoading = false;
              hasError = true;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: controller),
        if (isLoading) const Center(child: CircularProgressIndicator()),
        if (hasError && !isLoading)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Failed to load document'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    controller.reload();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
