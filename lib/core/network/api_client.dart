import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../errors/app_exception.dart';
import 'session_manager.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient({Dio? dio}) {
    _dio = dio ?? Dio();
    _dio.options = BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    // Custom interceptor for URL and Response printing
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final url = options.uri.toString();
          final isAuthEndpoint =
              url == ApiConstants.loginUrl || url == ApiConstants.logoutUrl;

          if (!isAuthEndpoint) {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString(AppConstants.keyAccessToken);
            if (token != null && token.isNotEmpty) {
              if (SessionManager.isTokenExpired(token)) {
                await SessionManager.handleUnauthorized();
                return handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.badResponse,
                    response: Response(
                      requestOptions: options,
                      statusCode: 401,
                      data: {
                        'apiOutContext': {
                          'code': '401',
                          'message': AppStrings.sessionExpiredMessage,
                        },
                      },
                    ),
                  ),
                );
              }
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          if (options.data is FormData) {
            options.headers.remove('Content-Type');
          }

          _printRequestLog(options);
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          _printResponseLog(response);
          if (_isUnauthorizedPayload(response.data) &&
              response.requestOptions.uri.toString() != ApiConstants.loginUrl) {
            await SessionManager.handleUnauthorized();
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          _printErrorLog(error);
          final isLogin =
              error.requestOptions.uri.toString() == ApiConstants.loginUrl;
          if (!isLogin &&
              (error.response?.statusCode == 401 ||
                  _isUnauthorizedPayload(error.response?.data))) {
            await SessionManager.handleUnauthorized();
          }
          return handler.next(error);
        },
      ),
    );
  }

  static bool _isUnauthorizedPayload(dynamic data) {
    if (data is! Map) return false;
    final out = data['apiOutContext'];
    if (out is! Map) return false;
    final code = out['code']?.toString();
    final msg = out['message']?.toString().toLowerCase() ?? '';
    return code == '401' || msg.contains('jwt expired');
  }

  static void _printRequestLog(RequestOptions options) {
    developer.log('==================== API REQUEST ====================', name: 'ApiClient');
    developer.log('Request URL    : ${options.method} ${options.uri}', name: 'ApiClient');
    developer.log('Headers        : ${options.headers}', name: 'ApiClient');
    if (options.data != null) {
      developer.log('Payload        : ${options.data}', name: 'ApiClient');
    }
    developer.log('====================================================', name: 'ApiClient');
  }

  static void _printResponseLog(Response response) {
    developer.log('==================== API RESPONSE ====================', name: 'ApiClient');
    developer.log('URL            : ${response.requestOptions.uri}', name: 'ApiClient');
    developer.log('Status Code    : ${response.statusCode}', name: 'ApiClient');
    developer.log('Response Body  : ${response.data}', name: 'ApiClient');
    developer.log('====================================================', name: 'ApiClient');
  }

  static void _printErrorLog(DioException error) {
    developer.log('==================== API ERROR ====================', name: 'ApiClient');
    developer.log('URL            : ${error.requestOptions.uri}', name: 'ApiClient');
    developer.log('Status Code    : ${error.response?.statusCode}', name: 'ApiClient');
    developer.log('Message        : ${error.message}', name: 'ApiClient');
    developer.log('Response       : ${error.response?.data}', name: 'ApiClient');
    developer.log('==================================================', name: 'ApiClient');
  }

  Future<Response> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw AppException(message: 'Unexpected network error: $e');
    }
  }

  Future<Response> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw AppException(message: 'Unexpected network error: $e');
    }
  }

  AppException _handleDioError(DioException error) {
    String message = 'An unexpected error occurred';
    if (error.response?.data != null && error.response?.data is Map) {
      final data = error.response?.data as Map;
      if (data.containsKey('apiOutContext') && data['apiOutContext'] is Map) {
        final out = data['apiOutContext'] as Map;
        message = out['message']?.toString() ?? message;
        final errors = out['errors'];
        if (errors is List && errors.isNotEmpty) {
          final details = errors
              .whereType<Map>()
              .map((e) => e['message']?.toString())
              .whereType<String>()
              .where((m) => m.isNotEmpty)
              .join('\n');
          if (details.isNotEmpty) {
            message = details;
          }
        }
      } else if (data.containsKey('message')) {
        message = data['message'].toString();
      }
    } else if (error.message != null) {
      message = error.message!;
    }
    return AppException(
      message: message,
      statusCode: error.response?.statusCode,
      details: error.response?.data,
    );
  }
}
