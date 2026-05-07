import 'package:flutter/material.dart';
import 'package:government_handling/model/api_validation_model.dart';

class AppConstants {
  static const String appName = 'TN NUGARVOR';
  // static const String appName = 'Grievance Handling';

  //API URL Constants
  // static const String BASE_URL = 'https://new.dev-healthplanner.xyz/api/'; //Dev
  static const String baseURL =
      'http://164.164.197.17/admin/api_function'; //Prod
  static const String baseImgURL = 'http://164.164.197.17'; //Prod

  static const String baseImageUrl = "${AppConstants.baseImgURL}/admin";

  // static final String BASE_URL = AppConfig.instance.baseUrl;
  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  static Map<String, String> headers = {
    //"X-API-KEY": "OpalIndiaKeysinUse",
    'Charset': 'utf-8',
    'Accept': 'application/json',
  };
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();
  static late ApiValidationModel apiValidationModel;
  static const String token = 'token';
  static const String studentId = 'student_id';
  static const String USERMOBILE = 'user_mobile';
  static const String USERLATITUTE = 'user_latitude';
  static const String USERLONGITUTE = 'user_longitude';
  static const String USERADDRESS = 'user_address';
  static const String USERNAME = 'user_name';
  static const String Rupees = '₹';
  static const String EMAIL = 'user_email';
  static const String recruitersId = 'recruiter_id';
  static const String recruiterType = 'recruiter_type';
  static const String companyId = 'company_id';
  static const String companyDocId = 'company_document_id';
  static const String CompanyName = 'company_name';
  static const String CompanyId = 'company_id';
  static const String FcmToken = 'fcm_token';
  static const String recruiterToken = 'recruiter_token';
  static const String language = 'selected_language';

  static var imei;
}
