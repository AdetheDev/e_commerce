import 'package:get/get.dart';

import 'package:e_commerce_2/data/repository/product_repository.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import '../models/product_list_response.dart';

class ProductListController extends GetxController {
  ProductRepository productRepository = ProductRepository();

  var isLoading = false.obs;
  RxString selectedCategoryName = "All".obs;

  RxList<Products> products = <Products>[].obs;

  getAllProducts() async {

    products.clear();

    isLoading(true);
    try {
      var response = await productRepository.productList();
      isLoading(false);

      products.value = ProductListResponse.fromJson(response!.body)!.products!;

    } catch (e) {
      logItem(e.toString(), title: "Loading error");
      showSnackBar(title: "Error", message: e.toString());
    }
  }

  getProductsByCategory(String category) async {

    products.clear();

    isLoading(true);
    try {
      var response = await productRepository.productsByCategory(category);
      isLoading(false);

      products.value = ProductListResponse.fromJson(response!.body)!.products!;
    } catch (e) {
      logItem(e.toString(), title: "Loading error");
      showSnackBar(title: "Error", message: e.toString());
    }
  }
}
