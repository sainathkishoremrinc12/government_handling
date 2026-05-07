import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:government_handling/api_services/api_error_handdler.dart';

class GetApiServices {
  GetApiServices._privateConstructor();
  static final GetApiServices shared = GetApiServices._privateConstructor();

  final Dio _dio = Dio();

  Future<List<Model>> fetchData<Model>({
    required String baseUrl,
    required String endPoint,
    required Model Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParams,
  }) async {
    final fullUrl = '$baseUrl$endPoint';
    log(fullUrl);

    try {
      final stopwatch = Stopwatch()..start();

      final response = await _dio.get(
        fullUrl,
        queryParameters: queryParams,
        options: Options(headers: headers, validateStatus: (status) => true),
      );

      stopwatch.stop();
      log('⏱️ API Call [GET] took ${stopwatch.elapsedMilliseconds} ms');

      ApiErrorHandler.handleStatusCode(response.statusCode ?? 0);

      final data = response.data;

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data != null &&
          data.containsKey('data')) {
        final dynamic responseData = data['data'];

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
        log('Unexpected or empty response: $data');
        return [];
      }
    } catch (e, stackTrace) {
      log('fetchData() error: $e');
      log('StackTrace: $stackTrace');
      rethrow;
    }
  }
}
