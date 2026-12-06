
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';
import 'package:e_commerce_2/utils/end_points.dart';

import 'package:e_commerce_2/modules/auth/signin/models/signin_request.dart';
import '../api/api_client.dart';

class AuthRepository extends GetxService {
  ApiClient apiClient = ApiClient(appbaseurl: ApiEndpoints.baseUrl);

  new(ApiClient find);

  Future<Response?> signIn(SigninRequest body) async {
    String url = ApiEndpoints.login;
    return apiClient.postRequest(url: url, data: body.toJson());
  }

}