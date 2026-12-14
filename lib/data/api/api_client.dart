import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'api_exceptions.dart';

class ApiConfig {
  static const baseUrl = 'https://dummyjson.com';
  static const timeout = Duration(seconds: 15);
}

/// Thin wrapper around Dio. Every request goes through [_request], so all
/// network errors come out as a single [ApiException] type.
class ApiClient {
  ApiClient({required String appbaseurl, required LocalStorageHelper storageHelper})
      : _storageHelper = storageHelper,
        _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.timeout,
      receiveTimeout: ApiConfig.timeout,
      sendTimeout: ApiConfig.timeout,
      headers: {'Accept': 'application/json'})) {
    _dio.interceptors.addAll([
      // Attaches the auth token (if any) to every request.
      // It is read from secure storage, where login saves it.
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storageHelper.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
      // Logs requests/responses in debug builds only.
      if (kDebugMode) LogInterceptor(requestBody: true, responseBody: true), //optional
    ]);
  }

  final Dio _dio;
  final LocalStorageHelper _storageHelper;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? data, required bool auth}) =>
      _request(() => _dio.post(path, data: data));

  Future<dynamic> put(String path, {Object? data}) =>
      _request(() => _dio.put(path, data: data));

  Future<dynamic> delete(String path) => _request(() => _dio.delete(path));

  Future<dynamic> _request(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
