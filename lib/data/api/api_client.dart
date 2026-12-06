import 'dart:io';

import 'package:get/get.dart';

import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';

class ApiClient extends GetConnect implements GetxService {
  final LocalStorageHelper localStorageHelper = LocalStorageHelper();

  ApiClient({required String appbaseurl}) {
    baseUrl = appbaseurl;
    timeout = const Duration(seconds: 30);
    maxAuthRetries = 1;

    logItem(baseUrl, title: "My Base Url");
  }

  /// ---------------------------
  /// Build headers for each request
  /// ---------------------------
  Future<Map<String, String>> _buildHeaders({bool withAuth = true}) async {
    final token = await localStorageHelper.getAccessToken();

    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8'
    };

    if (withAuth && token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// ---------------------------
  /// GET REQUEST
  /// ---------------------------
  Future<Response?> getRequest({required String url}) async {
    try {
      logItem(url);

      final headers = await _buildHeaders();

      logItem(headers, title: "My header");
      final response = await get(url, headers: headers);

      if (response.statusCode == 401) {
        logout();
      }

      print(response.body.toString());
      return response;
    } catch (e) {
      print(e.toString());
      throw Exception(e);
    }
  }

  /// ---------------------------
  /// DELETE REQUEST
  /// ---------------------------
  Future<Response?> deleteRequest({required String url}) async {
    try {
      logItem(url);

      final headers = await _buildHeaders();
      final response = await delete(url, headers: headers);

      if (response.statusCode == 401) {
        logout();
      }

      print(response.body.toString());
      return response;
    } catch (e) {
      print(e.toString());
      throw Exception(e);
    }
  }

  /// ---------------------------
  /// POST REQUEST
  /// ---------------------------
  Future<Response?> postRequest({
    required String url,
    required Map<dynamic, dynamic> data,
  }) async {
    try {
      final headers = await _buildHeaders();

      final response = await post(
        url,
        data,
        headers: headers,
      );

      if (response.statusCode == null) {
        throw "Network Error! Check your internet connection";
      }

      if (response.statusCode == 500) {
        logout();
        throw Exception(response.body["message"]);
      }

      if (response.statusCode == 400) {
        throw Exception("Invalid Authentication. Kindly login again");
      }

      print(response.body.toString());
      return response;
    } on SocketException catch (e) {
      print('SocketException: ${e.message}');
      rethrow;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// ---------------------------
  /// PUT REQUEST
  /// ---------------------------
  Future<Response?> putRequest({
    required String url,
    required Map<dynamic, dynamic> data,
  }) async {
    try {
      final headers = await _buildHeaders();

      final response = await put(
        url,
        data,
        headers: headers,
      );

      if (response.statusCode == 401) {
        logout();
      }

      print(response.body.toString());
      return response;
    } catch (e) {
      print(e.toString());
      throw Exception(e);
    }
  }

  /// ---------------------------
  /// FILE UPLOAD REQUEST
  /// ---------------------------
  Future<Response?> postUploadRequest({
    required String url,
    required List<int> image,
  }) async {
    try {
      final language =
          await localStorageHelper.retrieveItem(key: "language") ?? 'en';

      final headers = {
        'Content-Type': 'multipart/form-data'
      };

      final form = FormData({
        'file': MultipartFile(image, filename: 'avatar.png'),
      });

      final response = await post(
        url,
        form,
        headers: headers,
      );

      if (response.statusCode == 401) {
        logout();
      }

      print(response.body.toString());
      return response;
    } catch (e) {
      print(e.toString());
      throw Exception(e);
    }
  }
}
