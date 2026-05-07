import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/api_services/device_info.dart';
import 'package:government_handling/api_services/post_api.dart';
import 'package:government_handling/api_services/post_api_services.dart';
import 'package:government_handling/enums/enum.dart';
import 'package:government_handling/flavors.dart';
import 'package:government_handling/model/api_validation_model.dart';
import 'package:government_handling/model/auth_base_model/registration_model.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/exception.dart';

import 'package:government_handling/util/global.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class UserProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isAuthorized = true;
  String? errorMessage;
  bool isApiValidationError = false;
  late PostApiService postApi;
  late APIService apiService;

  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  UserProvider() {
    postApi = PostApiService(sslPinned: F.sslPinningEnabled);
    apiService = APIService(sslPinned: F.sslPinningEnabled);

    if (kDebugMode) {
      print(
        '🔄 UserProvider initialized with SSL Pinning: ${F.sslPinningEnabled}',
      );
    }

    _initialize();
  }

  Future<void> _initialize() async {
    // Your existing initialization
    AppGlobal.deviceInfo = await DeviceInfoServices.getDeviceInfo();
  }

  Future<APIResp?> userLogin({required String email}) async {
    final data = {'page': 'login_otp', 'email': email};

    final resp = await apiService.post(
      data: data,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );
    print("resp: ${resp}");
    print("STATUS: ${resp.status}");
    print("DATA: ${resp.data}");
    print("FULL BODY: ${resp.fullBody}");
    if (resp.status) {
      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.data?.toString() ?? "Invalid credential.please try again!",
      );
    }
  }

  Future<APIResp?> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final data = {'page': 'login', 'otp': otp, 'email': email};

    final resp = await apiService.post(
      data: data,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );
    log(resp.statusCode.toString());
    log(resp.status.toString());
    if (resp.status) {
      RegistrationModel profile = RegistrationModel.fromMap(resp.fullBody);

      await secureStorage.write(key: AppConstants.token, value: profile.token);

      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.data?.toString() ?? "Invalid credential.please try again!",
      );
    }
  }

  Future<APIResp?> signUpsendOtpRequest({
    required String name,
    required String email,
    required String mobileNo,
  }) async {
    final data = {
      'page': 'registration_otp',
      'name': name,
      'email': email,
      'mobile_no': mobileNo,
    };

    final resp = await apiService.post(
      data: data,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );

    print(resp.statusCode);
    print("siki----------------------->");
    print(resp.status);
    print("viki------------------>");
    if (resp.status) {
      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.message?.toString() ?? "Invalid credential.please try again!",
      );
    }
  }

  Future<APIResp?> userRegister({
    required String name,
    required String email,
    required String mobileNo,
    required String otp,
  }) async {
    final data = {
      'page': 'registration',
      'otp': otp,
      'name': name,
      'email': email,
      'mobile_no': mobileNo,
    };

    final resp = await apiService.post(
      data: data,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );
    log(resp.statusCode.toString());
    log(resp.status.toString());
    if (resp.status) {
      RegistrationModel profile = RegistrationModel.fromMap(resp.fullBody);

      await secureStorage.write(key: AppConstants.token, value: profile.token);

      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.data?.toString() ?? "Invalid credential.please try again!",
      );
    }
  }

  Future<APIResp?> updateUserProfile({
    required String name,
    required String email,
    required String mobileNo,
    required String token,
    File? userImage, // make nullable
  }) async {
    final formData = FormData();
    formData.fields.addAll([
      MapEntry('page', 'profile_update'),
      MapEntry('name', name),
      MapEntry('email', email),
      MapEntry('mobile_no', mobileNo),
      MapEntry('token', token),
    ]);

    // Add image only if provided
    if (userImage != null) {
      // final mime =
      //     lookupMimeType(userImage.path)?.split('/') ??
      //     ['application', 'octet-stream'];
      final mimeType = lookupMimeType(userImage.path) ?? 'image/jpeg';
      formData.files.add(
        MapEntry(
          'profile',
          await MultipartFile.fromFile(
            userImage.path,
            filename: userImage.path.split('/').last,
            contentType: MediaType.parse(mimeType),
            // contentType: MediaType(mime[0], mime[1]),
          ),
        ),
      );
    }

    print("----- FORM DATA START -----");

    for (var field in formData.fields) {
      print("FIELD → ${field.key} : ${field.value}");
    }

    for (var file in formData.files) {
      final f = file.value;

      print("FILE → ${file.key}");
      print("   filename: ${f.filename}");
      print("   contentType: ${f.contentType}");
      print("   size(bytes): ${f.length}");

      // 👉 KB / MB convert
      final sizeKB = (f.length / 1024).toStringAsFixed(2);
      final sizeMB = (f.length / (1024 * 1024)).toStringAsFixed(2);

      print("   size(KB): $sizeKB KB");
      print("   size(MB): $sizeMB MB");
    }

    print("----- FORM DATA END -----");

    final resp = await apiService.post(
      data: formData,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );

    print('resp: ${resp}');

    if (resp.status) {
      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.data?.toString() ?? "Invalid credential. Please try again!",
      );
    }
  }

  Future<APIResp?> addComplaint({
    required String firstname,
    required String taluk,
    required String email,
    required String mobileNo,
    required String gender,
    required String businessName,
    required String address,
    required String districtId,
    required String pincode,
    required String complaintType,
    required String preComplaint,
    required String description,
    required String token,
    required File relevantA1,
    required File relevantA2,
    List<File>? billFiles,
  }) async {
    final formData = FormData();

    // Add basic fields
    formData.fields.addAll([
      MapEntry('page', 'complaint_add'),
      MapEntry('firstname', firstname),
      MapEntry('taluk', taluk),
      MapEntry('email', email),
      MapEntry('mobile_no', mobileNo),
      MapEntry('gender', gender),
      MapEntry('business_name', businessName),
      MapEntry('address', address),
      MapEntry('district_id', districtId),
      MapEntry('pincode', pincode),
      MapEntry('complaint_type', complaintType),
      MapEntry('pre_complaint', preComplaint),
      MapEntry('description', description),
      MapEntry('token', token),
    ]);

    // Helper to add file
    Future<void> addFileField(String fieldName, File file) async {
      final mime =
          lookupMimeType(file.path)?.split('/') ??
          ['application', 'octet-stream'];
      formData.files.add(
        MapEntry(
          fieldName,
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
            contentType: MediaType(mime[0], mime[1]),
          ),
        ),
      );
    }

    // Add Aadhaar front and back
    await addFileField('aadhar_front', relevantA1);
    await addFileField('aadhar_back', relevantA2);

    // ✅ Add multiple bill files as attachments[]
    if (billFiles != null && billFiles.isNotEmpty) {
      for (File file in billFiles) {
        final mime =
            lookupMimeType(file.path)?.split('/') ??
            ['application', 'octet-stream'];
        formData.files.add(
          MapEntry(
            'files[]',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
              contentType: MediaType(mime[0], mime[1]),
            ),
          ),
        );
      }
    }

    // Send request

    final resp = await apiService.post(
      data: formData,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );

    // Response handling
    if (resp.status) {
      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.data?.toString() ??
            "Failed to add complaint. Please try again!",
      );
    }
  }
  //-------------------------- Add Complaint Review--------------------------------------------------------

  Future<APIResp?> addComplaintReview({
    required String token,
    required String complantId,
    required String review,
  }) async {
    final data = {
      'page': 'add_review',
      'token': token,
      'review': review,
      'complaint_id': complantId,
    };

    final resp = await apiService.post(
      data: data,
      showNoInternet: false,
      auth: false,
      forceLogout: false,
      console: true,
      timeout: const Duration(seconds: 30),
    );
    print(resp.statusCode);
    print("siki----------------------->");
    print(resp.status);
    print("viki------------------>");
    if (resp.status) {
      return resp;
    } else if (!resp.status && resp.data == "Validation Error") {
      AppConstants.apiValidationModel = ApiValidationModel.fromJson(
        resp.fullBody,
      );
      isApiValidationError = true;
      notifyListeners();
      return resp;
    } else {
      throw APIException(
        type: APIErrorType.auth,
        message:
            resp.data?.toString() ?? "Invalid credential.please try again!",
      );
    }
  }
}
