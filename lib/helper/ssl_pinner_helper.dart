import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'dart:developer';

class SSLPinningHelper {
  static const String _certificate = """
-----BEGIN CERTIFICATE-----
MIIE/jCCA+agAwIBAgISBncjNqCNsL1j9qbIo3+RlLrsMA0GCSqGSIb3DQEBCwUA
MDMxCzAJBgNVBAYTAlVTMRYwFAYDVQQKEw1MZXQncyBFbmNyeXB0MQwwCgYDVQQD
EwNSMTMwHhcNMjUxMDIwMDM1MDQzWhcNMjYwMTE4MDM1MDQyWjAUMRIwEAYDVQQD
EwlhamF5My5jb20wggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQCjaYOo
Av7Ibn1hRbIrTZeVUrku2rcLtxR9hXOGKQNof3POUvkPHwLipX4N7C6lINtwEvW1
268Sgv/f9FXLBGFcINyBrtSuCOsCh35ANUihNL122HqFCuPScxUqIQ1GlxdVYiic
woFYtMPTLeGLMwNPs/bwRMR47SQJXPxluuGLjW4ae56ZYyxekTD4AIXKu0u2jE2T
JpikWfMDw1jqixv+mQ1yJNfJ3/tEy2jYh5fLE+mpq6YCDiAL7fuBLhW7dIw/cZu4
dYRVn7maZKJpRySiifCiOFkb6P43A2pplm+NgfSDeOfe4wef1FSCrtNi++Y3Btga
euWteH8+WKYkXKvTAgMBAAGjggIpMIICJTAOBgNVHQ8BAf8EBAMCBaAwHQYDVR0l
BBYwFAYIKwYBBQUHAwEGCCsGAQUFBwMCMAwGA1UdEwEB/wQCMAAwHQYDVR0OBBYE
FCAu8fmxSZq+D0zlLXTGTgfCKbRfMB8GA1UdIwQYMBaAFOernw8sM6BT015PeMiy
hA471pIzMDMGCCsGAQUFBwEBBCcwJTAjBggrBgEFBQcwAoYXaHR0cDovL3IxMy5p
LmxlbmNyLm9yZy8wIwYDVR0RBBwwGoIJYWpheTMuY29tgg13d3cuYWpheTMuY29t
MBMGA1UdIAQMMAowCAYGZ4EMAQIBMC8GA1UdHwQoMCYwJKAioCCGHmh0dHA6Ly9y
MTMuYy5sZW5jci5vcmcvMTA5LmNybDCCAQQGCisGAQQB1nkCBAIEgfUEgfIA8AB1
AEmcm2neHXzs/DbezYdkprhbrwqHgBnRVVL76esp3fjDAAABmf/zN70AAAQDAEYw
RAIgLMvjmdXVd2Z2gpCyvzISu+yze5r4o1GRBhlOzeMfx30CICDNSa91doLVqbZn
lxZmhZ/6hmLdDbQsa55dSPVdf7SwAHcAlpdkv1VYl633Q4doNwhCd+nwOtX2pPM2
bkakPw/KqcYAAAGZ//M3+QAABAMASDBGAiEA5AKjNV0eNtSlBhTRGkqEa3fvaXc7
sgdc2nT/Lg6LLVkCIQCDwCTpC9I/gFFy1lx78+uhTak4PokqSIrZEfNCjlv3STAN
BgkqhkiG9w0BAQsFAAOCAQEAmpB5mTMIR05OC/bKl7Jv2RJPZ5GycMNoHEEBx4ID
0zuC9YbsptkbiQx6p0y8YgBy95938NdFmhdu0bvRPmxaU/82Fxs0zBcj95v10J27
QWkrGuz8pZIswsHDvJTO/5UMHvlJe/pxycJyCGZkeaWklcOdGeDliKkFgEd15Cdm
tH9dMISv+gd3aoYHwDlEc6QUym+3Y+5KtNbijk83Kw/mhoTvlwWsNWWVjeJKwqtP
RLeskukDBnJIOhW+2UZSZru9W84RRDg0Q+ReEgKe/LO7zDRNZwXgGahUaHqgh4J+
0Y+m31WNHlfgdG4Ma5J1RNP3hI+ZYAP0cWFRfl1hEwFGKA==
-----END CERTIFICATE-----
""";

  static Dio createDioWithPinning({bool enablePinning = true}) {
    final dio = Dio();

    if (enablePinning && !kIsWeb) {
      // SSL Pinning for mobile platforms
      final httpClientAdapter = dio.httpClientAdapter;
      if (httpClientAdapter is IOHttpClientAdapter) {
        httpClientAdapter.onHttpClientCreate = (client) {
          final SecurityContext context = SecurityContext();
          context.setTrustedCertificatesBytes(utf8.encode(_certificate));
          return HttpClient(context: context);
        };
      }

      // Add certificate pinning interceptor
      dio.interceptors.add(CertificatePinningInterceptor());
    }

    // Common configuration
    dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30);

    return dio;
  }
}

class CertificatePinningInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      log(
        '🔐 SSL Pinning: Certificate verification enabled for ${options.uri.host}',
      );
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type == DioExceptionType.badCertificate) {
      if (kDebugMode) {
        log('❌ SSL Pinning Failed: Certificate mismatch');
      }
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: 'SSL Certificate verification failed',
          type: DioExceptionType.badCertificate,
        ),
      );
      return;
    }
    handler.next(err);
  }
}
