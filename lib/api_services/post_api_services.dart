import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:government_handling/api_services/api_error_handdler.dart';
import 'package:government_handling/config/app_config.dart';
import 'package:government_handling/helper/ssl_pinner_helper.dart';

class PostApiService {
  late Dio _dio;
  final String baseUrl = AppConfig.instance.baseUrl;
  final bool _sslPinned;

  PostApiService({bool sslPinned = false}) : _sslPinned = sslPinned {
    _dio = SSLPinningHelper.createDioWithPinning(enablePinning: _sslPinned);
  }

  Future<List<Model>> postFetchData<Model>({
    required String baseUrl,
    required Map<String, String> headers,
    required Model Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? body,
  }) async {
    try {
      log('🔗 POST Fetch URL: $baseUrl');
      log('🔐 SSL Pinning: ${_sslPinned ? "ENABLED" : "DISABLED"}');

      final response = await _dio.post(
        baseUrl,
        data: FormData.fromMap(body!),
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );
      log("✅ Response Status Code: ${response.statusCode}");

      ApiErrorHandler.handleStatusCode(response.statusCode ?? 0);
      final decoded = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          decoded != null &&
          decoded.containsKey('data')) {
        final dynamic responseData = decoded['data'];

        if (responseData is List) {
          return responseData
              .map((item) => fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (responseData is Map) {
          return [fromJson(responseData as Map<String, dynamic>)];
        } else {
          throw Exception('Invalid "data" type: ${responseData.runtimeType}');
        }
      } else {
        log('Unexpected or empty response: $decoded');
        return [];
      }
    } catch (e, stackTrace) {
      log('fetchData() error: $e');
      log('StackTrace: $stackTrace');
      rethrow;
    }
  }
}
