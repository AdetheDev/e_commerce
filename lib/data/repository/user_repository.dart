import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';
import 'package:e_commerce_2/utils/end_points.dart';

import '../api/api_client.dart';

class UserRepository extends GetxService {
  ApiClient apiClient = ApiClient(appbaseurl: ApiEndpoints.baseUrl);

  Future<Response?> userProfile() async {
    String url = ApiEndpoints.profile;
    return apiClient.getRequest(url: url);
  }
}