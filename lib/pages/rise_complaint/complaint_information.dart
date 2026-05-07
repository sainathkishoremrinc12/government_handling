import 'dart:io';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/helper/language_helper.dart';
import 'package:government_handling/model/complaint_model/complaint_type.dart';
import 'package:government_handling/model/complaint_model/district_model.dart';
import 'package:government_handling/model/complaint_model/predefind_complaint.dart';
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

class ComplaintInformation extends StatefulWidget {
  final TextEditingController firstNameController;
  // final TextEditingController lastNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;

  final String? selectedGender;

  const ComplaintInformation({
    super.key,
    required this.firstNameController,
    // required this.lastNameController,
    required this.emailController,
    required this.phoneController,

    this.selectedGender,
  });

  @override
  State<ComplaintInformation> createState() => _ComplaintInformationState();
}

class _ComplaintInformationState extends State<ComplaintInformation> {
  final _businessNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _mentionCauseController = TextEditingController();
  final _talukController = TextEditingController();
  UserProvider get userProvider => context.read<UserProvider>();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  ComplaintType? _selectedType;
  PredefindComplaint? _selectedComplaint;
  final List<File> _billFiles = [];
  bool _isSubmitted = false;
  DistrictModel? _selectedDistrict;
  String? selectedDistrictId;
  String? selectedComplaintTypeId;
  String? selectedPreComplaintId;
  String token = '';
  String selectedLanguage = '';
  File? _frontAadhaarImage;
  File? _backAadhaarImage;

  final ImagePicker _picker = ImagePicker();

  GetProvider get getProvider => context.read<GetProvider>();

  bool _isImage(File file) {
    final ext = file.path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png'].contains(ext);
  }

  Future<void> _pickImage(bool isFront) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 70,
                    maxWidth: 1080,
                  );
                  if (image != null) {
                    setState(() {
                      if (isFront) {
                        _frontAadhaarImage = File(image.path);
                      } else {
                        _backAadhaarImage = File(image.path);
                      }
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 70,
                    maxWidth: 1080,
                  );
                  if (image != null) {
                    setState(() {
                      if (isFront) {
                        _frontAadhaarImage = File(image.path);
                      } else {
                        _backAadhaarImage = File(image.path);
                      }
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImageOrFile() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LanguageHelper.getTranslatedText(
                  "Select option",
                  selectedLanguage,
                ),
                style: Styles.textStyleMedium(context),
                textScaler: TextScaler.linear(1),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColor.mainTextColor.withAlpha(20),
                  child: Icon(
                    Icons.photo_library,
                    color: AppColor.mainTextColor,
                  ),
                ),
                title: Text(
                  LanguageHelper.getTranslatedText(
                    'Pick Image from Gallery',
                    selectedLanguage,
                  ),
                  style: Styles.textStyleSmall(context),
                  textScaler: TextScaler.linear(1),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  _pickMultipleImages();
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColor.mainTextColor.withAlpha(20),
                  child: Icon(
                    Icons.photo_camera,
                    color: AppColor.mainTextColor,
                  ),
                ),
                title: Text(
                  LanguageHelper.getTranslatedText(
                    'Capture Image from Camera',
                    selectedLanguage,
                  ),
                  style: Styles.textStyleSmall(context),
                  textScaler: TextScaler.linear(1),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  _takePhoto();
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColor.fillColor.withAlpha(20),
                  child: Icon(Icons.attach_file, color: AppColor.mainTextColor),
                ),
                title: Text(
                  LanguageHelper.getTranslatedText(
                    "Pick File (PDF, DOC, etc.)",
                    selectedLanguage,
                  ),
                  style: Styles.textStyleSmall(context),
                  textScaler: TextScaler.linear(1),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  _pickMultipleFiles();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabel(String label, {bool isRequired = true}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text.rich(
      TextSpan(
        text: label,
        style: Styles.textStyleMedium(context),
        children: [
          if (isRequired)
            const TextSpan(
              text: " *",
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
      textScaler: TextScaler.linear(1),
    ),
  );

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey[300]!),
    );

    return TextField(
      controller: controller,
      style: Styles.textStyleSmall(context, color: AppColor.blackColor),

      maxLines: maxLines,
      keyboardType: hint == 'Pincode' || hint == "அஞ்சல் குறியீடு"
          ? TextInputType.number
          : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: Styles.textStyleSmall(
          context,
          color: AppColor.hintTextColor,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildCommonDropdown<T>({
    required String hint,
    required T? selectedItem,
    required List<T> items,
    required String Function(T) itemAsString,
    required String Function(T) getItemId,
    required bool Function(T, T) compareFn,
    required void Function(T?)? onChanged,
    String? searchHint,
  }) {
    return DropdownSearch<T>(
      items: (filter, infiniteScrollProps) async => items,
      selectedItem: selectedItem,
      itemAsString: itemAsString,
      onChanged: onChanged,
      compareFn: compareFn,

      decoratorProps: DropDownDecoratorProps(
        baseStyle: Styles.textStyleSmall(context),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: Styles.textStyleSmall(
            context,
            color: AppColor.hintTextColor,
          ),
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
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
        ),
      ),
      popupProps: PopupProps.menu(
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            hintText: searchHint ?? 'Search...',
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Future<void> _pickMultipleImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          for (var image in images) {
            _billFiles.add(File(image.path));
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking images: $e')));
    }
  }

  // Pick multiple files
  Future<void> _pickMultipleFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
      );

      if (result != null) {
        setState(() {
          for (var file in result.files) {
            if (file.path != null) {
              _billFiles.add(File(file.path!));
            }
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking files: $e')));
    }
  }

  // Take photo with camera
  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1080,
      );
      if (image != null) {
        setState(() {
          _billFiles.add(File(image.path));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error taking photo: $e')));
    }
  }

  // Remove file at specific index
  void _removeFile(int index) {
    setState(() {
      _billFiles.removeAt(index);
    });
  }

  // Get file icon based on extension
  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _mentionCauseController.dispose();
    _talukController.dispose();
    super.dispose();
  }

  Future<void> getData() async {
    setState(() {
      getProvider.isLoading = true;
    });
    await getProvider.fetchDistrict();
    await getProvider.fetchCompaintType();
    await getProvider.fetchPredefindCompaint();
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    SharedPreferences perfs = await SharedPreferences.getInstance();

    selectedLanguage = perfs.getString(AppConstants.language) ?? 'English';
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
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          LanguageHelper.getTranslatedText(
            "Complaint Information",
            selectedLanguage,
          ),
          style: Styles.textStyleMedium(context),
          textScaler: TextScaler.linear(1),
        ),
        centerTitle: true,
        elevation: 0,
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
              padding: const EdgeInsets.all(16),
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
                            Icons.check,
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
                            color: _isSubmitted
                                ? Colors.green[100]
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.info_outline,
                            color: _isSubmitted ? Colors.green : Colors.black,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    LanguageHelper.getTranslatedText(
                      "Complaint Details",
                      selectedLanguage,
                    ),
                    style: Styles.textStyleLarge(context, color: Colors.black),
                    textScaler: TextScaler.linear(1),
                  ),
                  Text(
                    LanguageHelper.getTranslatedText(
                      "Note : Please Fill All the Mandatory Fields",
                      selectedLanguage,
                    ),
                    style: Styles.textStyleExtraSmall(
                      context,
                      color: Colors.red,
                    ),
                    textScaler: TextScaler.linear(1),
                  ),
                  SizedBox(height: 20),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Business Name",
                      selectedLanguage,
                    ),
                  ),

                  _buildTextField(
                    _businessNameController,
                    LanguageHelper.getTranslatedText(
                      "Business Name",
                      selectedLanguage,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Address",
                      selectedLanguage,
                    ),
                  ),
                  _buildTextField(
                    _addressController,
                    LanguageHelper.getTranslatedText(
                      "Address",
                      selectedLanguage,
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  _buildLabel(
                    LanguageHelper.getTranslatedText("Taluk", selectedLanguage),
                  ),

                  _buildTextField(
                    _talukController,
                    LanguageHelper.getTranslatedText("Taluk", selectedLanguage),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "District",
                      selectedLanguage,
                    ),
                  ),
                  _buildCommonDropdown<DistrictModel>(
                    hint: LanguageHelper.getTranslatedText(
                      "Select District",
                      selectedLanguage,
                    ),
                    selectedItem: _selectedDistrict,
                    items: getProvider.district,
                    itemAsString: (d) => d.districtName ?? '',
                    getItemId: (d) => d.districtId ?? '',
                    compareFn: (a, b) => a.districtId == b.districtId,
                    onChanged: (val) {
                      setState(() {
                        _selectedDistrict = val;
                        selectedDistrictId = val?.districtId;
                      });
                    },
                    searchHint: 'Search district...',
                  ),

                  const SizedBox(height: 16),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Pincode",
                      selectedLanguage,
                    ),
                  ),
                  _buildTextField(
                    _pincodeController,
                    LanguageHelper.getTranslatedText(
                      "Pincode",
                      selectedLanguage,
                    ),
                  ),

                  const SizedBox(height: 16),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Choose Type",
                      selectedLanguage,
                    ),
                  ),
                  _buildCommonDropdown<ComplaintType>(
                    hint: LanguageHelper.getTranslatedText(
                      "Select Complaint Type",
                      selectedLanguage,
                    ),
                    selectedItem: _selectedType,
                    items: getProvider.complaintType,
                    itemAsString: (c) => c.complaintTypeName ?? '',
                    getItemId: (c) => c.complaintTypeId ?? '',
                    compareFn: (a, b) => a.complaintTypeId == b.complaintTypeId,
                    onChanged: (val) {
                      setState(() {
                        _selectedType = val;
                        selectedComplaintTypeId = val?.complaintTypeId;
                      });
                    },
                    searchHint: LanguageHelper.getTranslatedText(
                      "Search complaint type...",
                      selectedLanguage,
                    ),
                  ),

                  const SizedBox(height: 16),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Complaints",
                      selectedLanguage,
                    ),
                  ),
                  _buildCommonDropdown<PredefindComplaint>(
                    hint: LanguageHelper.getTranslatedText(
                      "Select Complaint",
                      selectedLanguage,
                    ),
                    selectedItem: _selectedComplaint,
                    items: getProvider.predeFindComplaint,
                    itemAsString: (p) => p.preComplaintName ?? '',
                    getItemId: (p) => p.preComplaintId ?? '',
                    compareFn: (a, b) => a.preComplaintId == b.preComplaintId,
                    onChanged: (val) {
                      setState(() {
                        _selectedComplaint = val;
                        selectedPreComplaintId = val?.preComplaintId;
                      });
                    },
                    searchHint: LanguageHelper.getTranslatedText(
                      "Search complaint...",
                      selectedLanguage,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Mentions The Cause",
                      selectedLanguage,
                    ),
                  ),
                  _buildTextField(
                    _mentionCauseController,
                    LanguageHelper.getTranslatedText("Cause", selectedLanguage),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Upload Your Relevant Attachment",
                      selectedLanguage,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickImage(true),
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _frontAadhaarImage != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      _frontAadhaarImage!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.upload_file,
                                        size: 32,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        LanguageHelper.getTranslatedText(
                                          'Attachment 1',
                                          selectedLanguage,
                                        ),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickImage(false),
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _backAadhaarImage != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      _backAadhaarImage!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.upload_file,
                                        size: 32,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        LanguageHelper.getTranslatedText(
                                          'Attachment 2',
                                          selectedLanguage,
                                        ),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _buildLabel(
                    LanguageHelper.getTranslatedText(
                      "Upload Your Bills",
                      selectedLanguage,
                    ),
                  ),
                  GestureDetector(
                    onTap: _pickImageOrFile,
                    child: Container(
                      width: double.infinity,
                      height: 120,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade100),
                      ),
                      child: _billFiles.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.upload_file,
                                    color: Colors.black45,
                                    size: 40,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    LanguageHelper.getTranslatedText(
                                      "Tap to upload files",
                                      selectedLanguage,
                                    ),
                                    style: TextStyle(
                                      color: Colors.black45,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _billFiles.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final file = _billFiles[index];
                                final isImage = _isImage(file);
                                final fileName = file.path.split('/').last;
                                final extension = fileName.split('.').last;

                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 90,
                                      height: 90,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      child: isImage
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.file(
                                                file,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  _getFileIcon(extension),
                                                  size: 32,
                                                  color: Colors.blue,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  fileName.length > 12
                                                      ? '${fileName.substring(0, 9)}...'
                                                      : fileName,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                    ),
                                    // Remove button
                                    Positioned(
                                      top: -2,
                                      right: -5,
                                      child: GestureDetector(
                                        onTap: () => _removeFile(index),
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ),

                  SizedBox(height: 10),
                  Center(
                    child: Text(
                      LanguageHelper.getTranslatedText(
                        "Upload Your Bills Here",
                        selectedLanguage,
                      ),
                      style: Styles.textStyleMedium(context),
                      textScaler: TextScaler.linear(1),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () async {
                      if (_validateForm()) {
                        setState(() => _isSubmitted = true);
                        await handleComplaintRegister();
                        await _showSuccessDialog(context);
                      }
                    },

                    child: Container(
                      height: 50,
                      width: screenWidth,
                      decoration: BoxDecoration(
                        color: AppColor.fillColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(25),
                      ),

                      child: Center(
                        child: Text(
                          LanguageHelper.getTranslatedText(
                            "Submit",
                            selectedLanguage,
                          ),
                          style: Styles.textStyleLarge(
                            context,
                            color: AppColor.fillColor,
                          ),
                          textScaler: TextScaler.linear(1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  bool _validateForm() {
    if (widget.selectedGender == null ||
        _frontAadhaarImage == null ||
        _backAadhaarImage == null ||
        selectedDistrictId == null ||
        selectedComplaintTypeId == null ||
        selectedPreComplaintId == null ||
        _businessNameController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _pincodeController.text.isEmpty ||
        _mentionCauseController.text.isEmpty ||
        _billFiles.isEmpty ||
        widget.firstNameController.text.isEmpty ||
        // widget.lastNameController.text.isEmpty ||
        widget.emailController.text.isEmpty) {
      AppDialogue.toast(
        LanguageHelper.getTranslatedText(
          "PleaseFillMandatoryFields",
          selectedLanguage,
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _showSuccessDialog(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              Text(
                LanguageHelper.getTranslatedText("Success!", selectedLanguage),
                style: Styles.textStyleLarge(context),
                textScaler: TextScaler.linear(1),
              ),
              const SizedBox(height: 8),
              Text(
                LanguageHelper.getTranslatedText(
                  "Your request was received successfully,\nwe’ll get back to you within 48 hours.",
                  selectedLanguage,
                ),
                textAlign: TextAlign.center,
                style: Styles.textStyleSmall(
                  context,
                  color: AppColor.hintTextColor,
                ),
                textScaler: TextScaler.linear(1),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        AppRouteName.appPage.push(context, args: 0);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.fillColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.home, color: AppColor.mainTextColor),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                LanguageHelper.getTranslatedText(
                                  "Back To Home",
                                  selectedLanguage,
                                ),
                                style: Styles.textStyleSmall(
                                  context,
                                  color: AppColor.fillColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                                textScaler: TextScaler.linear(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        AppRouteName.appPage.push(context, args: 1);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade300.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.gps_fixed,
                              color: Colors.orange.shade300,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                LanguageHelper.getTranslatedText(
                                  "Track Your Ticket",
                                  selectedLanguage,
                                ),
                                style: Styles.textStyleSmall(
                                  context,
                                  color: Colors.orange.shade300,
                                ),
                                overflow: TextOverflow.ellipsis,
                                textScaler: TextScaler.linear(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> handleComplaintRegister() async {
    FocusScope.of(context).unfocus();

    try {
      await AppDialogue.openLoadingDialogAfterClose(
        context,
        text: "Loading...",
        load: () async {
          return await userProvider.addComplaint(
            firstname: widget.firstNameController.text,
            taluk: _talukController.text,
            email: widget.emailController.text,
            mobileNo: widget.phoneController.text,
            gender: widget.selectedGender!,
            businessName: _businessNameController.text,
            address: _addressController.text,
            districtId: selectedDistrictId!,
            pincode: _pincodeController.text,
            complaintType: selectedComplaintTypeId!,
            preComplaint: selectedPreComplaintId!,
            description: _mentionCauseController.text,
            billFiles: _billFiles,
            token: token,
            relevantA1: _frontAadhaarImage!,
            relevantA2: _backAadhaarImage!,
          );
        },
        afterComplete: (resp) async {
          if (resp!.status) {
            AppDialogue.toast(resp.message!);
          } else {
            AppDialogue.toast(resp.message!);
          }
        },
      );
    } on Exception catch (e) {
      ExceptionHandler.showMessage(context, e);
    }
  }
}
