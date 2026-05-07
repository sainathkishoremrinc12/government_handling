import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:government_handling/config/app_config.dart';
import 'package:government_handling/enums/enum.dart';
import 'package:government_handling/helper/ssl_pinner_helper.dart';
import 'package:government_handling/pages/widgets/dilogue/warnings.dart';
import 'package:government_handling/util/exception.dart';
import 'package:government_handling/util/global.dart';

class _Basic {
  const _Basic();
}

class APIService {
  String token = '';
  String recruiterToken = '';
  late Dio _dio;
  final bool _sslPinned;
  static SecurityContext? securityContext;

  // Constructor with SSL pinning option
  APIService({bool sslPinned = false}) : _sslPinned = sslPinned {
    _dio = SSLPinningHelper.createDioWithPinning(enablePinning: _sslPinned);
  }

  // ignore: library_private_types_in_public_api
  static const _Basic basic = _Basic();
  static const _defaultToken = '';

  Future<APIResp> post({
    required Object? data,
    bool console = true,
    bool auth = true,
    bool showNoInternet = true,
    Duration? timeout,
    Map<String, String>? params,
    bool forceLogout = true,
    Map<String, String>? headers,
  }) async {
    return await _callAPI(
      data: data,
      params: params,
      headers: headers,
      isPost: true,
      console: console,
      auth: auth,
      showNoInternet: showNoInternet,
      timeout: timeout,
      forceLogout: forceLogout,
    );
  }

  Future<APIResp> get({
    bool console = true,
    Map<String, String>? params,
    bool auth = true,
    bool showNoInternet = true,
    Duration? timeout,
    bool forceLogout = true,
    Object? data,
    CancelToken? cancelToken,
  }) async {
    return await _callAPI(
      data: data,
      isPost: false,
      cancelToken: cancelToken,
      console: console,
      auth: auth,
      params: params,
      showNoInternet: showNoInternet,
      timeout: timeout,
      forceLogout: forceLogout,
    );
  }

  Future<APIResp> noInternetDialogue({
    bool isPost = false,
    Object? data,
    bool console = true,
    bool auth = true,
    bool showNoInternet = true,
    Duration? timeout,
    Map<String, String>? params,
    bool forceLogout = true,
    Map<String, String>? headers,
  }) async {
    return await NoInternetScreen.show(AppGlobal.context).then((value) async {
      if (isPost) {
        return await post(
          data: data as Map<String, dynamic>?,
          console: console,
          auth: auth,
          showNoInternet: showNoInternet,
          params: params,
          timeout: timeout,
          forceLogout: forceLogout,
          headers: headers,
        );
      } else {
        return await get(
          console: console,
          auth: auth,
          showNoInternet: showNoInternet,
          params: params,
          timeout: timeout,
          forceLogout: forceLogout,
        );
      }
    });
  }

  Future<APIResp> _callAPI({
    isPost = false,
    Map<String, String>? params,
    Object? data,
    Map<String, String>? headers,
    bool console = true,
    bool auth = true,
    bool showNoInternet = true,
    Duration? timeout,
    bool forceLogout = true,
    CancelToken? cancelToken,
  }) async {
    params ??= {};
    console = kDebugMode && console;

    final String urls = AppConfig.instance.baseUrl;
    Map<String, String> urlParameters = Map<String, String>.from(
      Uri.parse(urls).queryParameters,
    );
    urlParameters.addAll(params);
    Uri uri = Uri.parse(urls).replace(queryParameters: urlParameters);
    print('url: $uri');
    print('console: $console');

    if (console) {
      log('🌐 ${isPost ? "POST" : "GET"} URL: $uri');
      log('🔐 SSL Pinning: ${_sslPinned ? "ENABLED" : "DISABLED"} $_sslPinned');
      if (data != null) {
        if (data is FormData) {
          final Map map = Map.fromEntries(data.fields);
          log(jsonEncode(map), name: "DATASET");
        } else {
          log(jsonEncode(data), name: "DATASET");
        }
      }
    }
    print('token: $token');

    try {
      final options = Options(
        headers:
            headers ??
            {
              'Authorization': token.isEmpty
                  ? "Bearer $recruiterToken"
                  : "Bearer $token",
              'Content-Type': isPost
                  // ? 'multipart/form-data'
                  ? 'application/x-www-form-urlencoded'
                  : 'application/json',
            },
        validateStatus: (status) => true,
      );

      late Response resp;

      if (isPost) {
        resp = await _dio.post(
          uri.toString(),
          cancelToken: cancelToken,
          data: data is Map<String, dynamic> ? FormData.fromMap(data) : data,
          options: options,
        );

        log("✅ resp status: ${resp}");
      } else {
        resp = await _dio.get(uri.toString(), data: data, options: options);
        print('resp else status: ${resp.statusCode}');
      }

      log("✅ API Call Successful");
      print(resp.statusCode);
      log('🔗 Status Code: ${resp.statusCode}');
      log('📦 Raw Response Body: ${resp.data}');

      final statusCode = resp.statusCode;
      final responseData = resp.data;

      if (responseData is String && responseData.trim().isEmpty) {
        throw Exception("❌ Empty response body from server");
      }

      final parsedJson = responseData is String
          ? jsonDecode(responseData)
          : responseData;

      log(jsonEncode(parsedJson), name: 'RESPONSE');
      if (console) {
        log(jsonEncode(parsedJson), name: 'RESPONSE');
        print(
          '📄 Response Data: $parsedJson',
        ); // ✅ Fixed: Use print instead of log
      }

      return APIResp.fromJson(parsedJson, statusCode);
    } on SocketException {
      if (showNoInternet) {
        return await noInternetDialogue(
          console: console,
          auth: auth,
          params: params,
          timeout: timeout,
          data: data,
          isPost: isPost,
          showNoInternet: showNoInternet,
          headers: headers,
        );
      }
      throw InternetException();
    } on FormatException {
      throw APIException(type: APIErrorType.other);
    } on TimeoutException {
      rethrow;
    } on DioException catch (e) {
      print(e.response?.data);
      if (e.response?.statusCode == 401) {
        throw APIException(
          type: APIErrorType.auth,
          message: "Invalid Login.please try again!",
        );
      }
      if (CancelToken.isCancel(e)) {
        rethrow;
      }
      if (e.type == DioExceptionType.connectionError) {
        if (showNoInternet) {
          // Handle connection error with no internet dialogue if needed
        }
        throw APIException(
          type: APIErrorType.internalServerError,
          message: e.message ?? '',
        );
      }

      if (e.response?.statusCode == 404) {
        throw APIException(
          type: APIErrorType.urlNotFound,
          message: AppGlobal.urlNotExistMsg,
        );
      } else if (e.response?.statusCode == 500) {
        log(
          (e.response?.data?.toString().length ?? 0) > 1000
              ? e.response!.data!.toString().substring(0, 1000)
              : (e.response?.data?.toString() ?? "Unknown"),
          name: "INTERNAL SERVER ERROR",
        );
        print(e.response!.data);
        throw APIException(
          type: APIErrorType.internalServerError,
          message: e.response?.data ?? '',
        );
      }
      log("DIO Exception==>${e.message} ${e.type} ${e.response?.statusCode} ");
      throw APIException(type: APIErrorType.other);
    } catch (e, stack) {
      log("❌ Exception: $e");
      log("🧵 StackTrace: $stack");
      return APIResp(
        status: false,
        statusCode: 500,
        data: "Something went wrong",
        fullBody: null,
      );
    }
  }
}

class APIResp {
  final bool status;
  final int? statusCode;
  final dynamic data;
  final dynamic fullBody;
  final String? message;

  factory APIResp.fromJson(dynamic json, int? statusCode) {
    return APIResp(
      status: json['success'] ?? false,
      statusCode: statusCode,
      data: json['data'],
      message: json['message'],
      fullBody: json,
    );
  }

  APIResp({
    this.status = false,
    this.data,
    this.fullBody,
    this.statusCode,
    this.message,
  });
}
