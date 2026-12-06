import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';

import 'package:e_commerce_2/utils/end_points.dart';
import '../api/api_client.dart';

class ProductRepository extends GetxService {
  ApiClient apiClient = ApiClient(appbaseurl: ApiEndpoints.baseUrl);

  Future<Response?> productCategories() async {
    String url = ApiEndpoints.productCategories;
    return apiClient.getRequest(url: url);
  }

  Future<Response?> productList() async {
    String url = ApiEndpoints.products;
    return apiClient.getRequest(url: url);
  }
  Future<Response?> productsByCategory(String category) async {
    String url = "${ApiEndpoints.productsByCategory}/$category";
    return apiClient.getRequest(url: url);
  }
}