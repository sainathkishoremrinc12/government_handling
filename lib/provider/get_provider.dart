import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:government_handling/api_services/post_api_services.dart';
import 'package:government_handling/config/app_config.dart';
import 'package:government_handling/flavors.dart';
import 'package:government_handling/model/banner/banner_model.dart';
import 'package:government_handling/model/complaint_model/complaint_tickect_model.dart';
import 'package:government_handling/model/complaint_model/complaint_tickect_track_model.dart';
import 'package:government_handling/model/complaint_model/complaint_type.dart';
import 'package:government_handling/model/complaint_model/district_model.dart';
import 'package:government_handling/model/complaint_model/predefind_complaint.dart';
import 'package:government_handling/model/dashboard/overview_dashboard_model.dart';
import 'package:government_handling/model/profile/profile_model.dart';
import 'package:government_handling/model/reviwes/complaint_reviews.dart';

class GetProvider extends ChangeNotifier {
  String token = '';
  bool isLoading = false;
  bool isAuthorized = true;
  bool isApiValidationError = false;
  String? errorMessage;
  late PostApiService postApi;

  GetProvider() {
    postApi = PostApiService(sslPinned: F.sslPinningEnabled);
    _initialize();
  }

  void _initialize() {
    if (kDebugMode) {
      log(
        '🔄 GetProvider initialized with SSL Pinning: ${F.sslPinningEnabled}',
      );
    }
  }

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
  //variables

  List<DistrictModel> _district = [];
  List<ComplaintType> _complaintType = [];
  List<PredefindComplaint> _preComplaint = [];
  List<BannerModel> _banner = [];
  List<ProfileModel> _profile = [];
  List<ComplaintTicketModel> _complaintTickects = [];
  List<ComplaintTrackingModel> _complaintTracking = [];
  List<OverViewDashboardModel> _overviewDashboard = [];
  List<ComplaintReviews> _complaintReviews = [];

  //getter

  List<DistrictModel> get district => _district;
  List<ComplaintType> get complaintType => _complaintType;
  List<PredefindComplaint> get predeFindComplaint => _preComplaint;
  List<BannerModel> get banner => _banner;
  List<ProfileModel> get profile => _profile;
  List<ComplaintTicketModel> get complaintTickects => _complaintTickects;
  List<ComplaintTrackingModel> get complaintTracking => _complaintTracking;
  List<OverViewDashboardModel> get overviewDashboard => _overviewDashboard;
  List<ComplaintReviews> get complaintReviews => _complaintReviews;

  // BaseUrl
  final String baseUrl = AppConfig.instance.baseUrl;

  //-----------------------------------------GET ALL DISTRICT----------------------------------------------------

  Future<void> fetchDistrict() async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<DistrictModel> fetchDistrict = await postApi.postFetchData(
        baseUrl: baseUrl,

        headers: headers,
        fromJson: (json) => DistrictModel.fromJon(json),
        body: {"page": "district_list"},
      );
      _district = fetchDistrict;
      notifyListeners();
      log('✅ All District data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch All District: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //------------------------------------------FETCH ALL COMPLAINT TYPE ---------------------------------

  Future<void> fetchCompaintType() async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<ComplaintType> fetchComplaintType = await postApi
          .postFetchData(
            baseUrl: baseUrl,

            headers: headers,
            fromJson: (json) => ComplaintType.fromJon(json),
            body: {"page": "complaint_type_list"},
          );
      _complaintType = fetchComplaintType;
      notifyListeners();
      log('✅ All ComplaintType data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch All ComplaintType: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //------------------------------FECTH PRE COMPLAINT------------------------------------------------------

  Future<void> fetchPredefindCompaint() async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<PredefindComplaint> fetchPredefindComplaint = await postApi
          .postFetchData(
            baseUrl: baseUrl,

            headers: headers,
            fromJson: (json) => PredefindComplaint.fromJon(json),
            body: {"page": "predefined_complaints"},
          );
      _preComplaint = fetchPredefindComplaint;
      notifyListeners();
      log('✅ All PredefindComplaint data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch All PredefindComplaint: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }
  //-------------------------------------FETCH BANNER------------------------------------------

  Future<void> fetchBanner() async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<BannerModel> fetchBanner = await postApi.postFetchData(
        baseUrl: baseUrl,

        headers: headers,
        fromJson: (json) => BannerModel.fromJon(json),
        body: {"page": "banners"},
      );
      _banner = fetchBanner;
      notifyListeners();
      log('✅ All Banner data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch All Banner: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //--------------------------------------GET USER PROFILE------------------------------------------------

  Future<void> fetchUserProfile(String token) async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<ProfileModel> fetchUserProfile = await postApi.postFetchData(
        baseUrl: baseUrl,

        headers: headers,
        fromJson: (json) => ProfileModel.fromJson(json),
        body: {"page": "profile_get", "token": token},
      );
      _profile = fetchUserProfile;
      notifyListeners();
      print('✅ All UserProfile data $fetchUserProfile');
      log('✅ All UserProfile data fetched successfully');
      print('✅ All UserProfile data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch UserProfile: $errorMessage');
      print('❌ Error in fetch UserProfile: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //-------------------------- On Going Complaints Tickects ----------------------------------------------

  Future<void> fetchOnGoingComplaints(String token) async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<ComplaintTicketModel> fetchOnGoingComplaint = await postApi
          .postFetchData(
            baseUrl: baseUrl,
            headers: headers,
            fromJson: (json) => ComplaintTicketModel.fromJson(json),
            body: {"page": "complaint_list", "token": token},
          );
      _complaintTickects = fetchOnGoingComplaint;
      notifyListeners();
      log('✅ All OnGoingComplaints data fetched successfully');
      print('✅ All OnGoingComplaints data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch OnGoingComplaints: $errorMessage');
      print('❌ Error in fetch OnGoingComplaints: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //----------------------------- Fetch Resolved Complaint Tickects ----------------------------------------------

  Future<void> fetchReSolvedComplaints(String token) async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<ComplaintTicketModel> fetchReSolvedComplaints = await postApi
          .postFetchData(
            baseUrl: baseUrl,
            headers: headers,
            fromJson: (json) => ComplaintTicketModel.fromJson(json),
            body: {"page": "completed_list", "token": token},
          );
      _complaintTickects = fetchReSolvedComplaints;
      notifyListeners();
      log('✅ All ReSolvedComplaints data fetched successfully');
      print('✅ All ReSolvedComplaints data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch ReSolvedComplaints: $errorMessage');
      print('❌ Error in fetch ReSolvedComplaints: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //------------------------------ Fetch Complaint Tracking ----------------------------------------------

  Future<void> fetchComplaintTrack(String complaintId) async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<ComplaintTrackingModel> fetchCompaintTrack = await postApi
          .postFetchData(
            baseUrl: baseUrl,
            headers: headers,
            fromJson: (json) => ComplaintTrackingModel.fromJson(json),
            body: {"page": "complaint_track", "complaint_id": complaintId},
          );
      _complaintTracking = fetchCompaintTrack;
      notifyListeners();
      log('✅ All ComplaintTracking data fetched successfully');
      print('✅ All ComplaintTracking data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch ComplaintTracking: $errorMessage');
      print('❌ Error in fetch ComplaintTracking: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //------------------------------ Fetch Overview Dashboard ----------------------------------------------

  Future<void> fetchOverViewDashboard(String token) async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<OverViewDashboardModel> fetchOverViewDashboard = await postApi
          .postFetchData(
            baseUrl: baseUrl,
            headers: headers,
            fromJson: (json) => OverViewDashboardModel.fromJson(json),
            body: {"page": "dashboard", "token": token},
          );
      _overviewDashboard = fetchOverViewDashboard;
      notifyListeners();
      log('✅ All OverviewDashboard data fetched successfully');
      print('✅ All OverviewDashboard data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch OverviewDashboard: $errorMessage');
      print('❌ Error in fetch OverviewDashboard: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }

  //-----------------------------------Fetch Complaint Reviews----------------------------------------------
  Future<void> fetchComplaintReview(String complaintId) async {
    isLoading = true;
    errorMessage = null;
    try {
      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      final List<ComplaintReviews> fetchComplaintReview = await postApi
          .postFetchData(
            baseUrl: baseUrl,
            headers: headers,
            fromJson: (json) => ComplaintReviews.fromJson(json),
            body: {"page": "get_review", "complaint_id": complaintId},
          );
      _complaintReviews = fetchComplaintReview;
      notifyListeners();
      log('✅ All ComplaintReviews data fetched successfully');
      print('✅ All ComplaintReviews data fetched successfully');
    } catch (e) {
      errorMessage = e.toString();
      log('❌ Error in fetch ComplaintReviews: $errorMessage');
      print('❌ Error in fetch ComplaintReviews: $errorMessage');
    }
    isLoading = false;
    notifyListeners();
  }
}
