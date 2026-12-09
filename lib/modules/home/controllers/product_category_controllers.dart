import 'dart:convert';

import 'package:get/get.dart';
import 'package:e_commerce_2/data/repository/product_repository.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import 'package:e_commerce_2/modules/home/models/product_category.dart';

class CategoryController extends GetxController {
  CategoryController({ProductRepository? productRepository})
      : _productRepository = productRepository ?? Get.find<ProductRepository>();

  final ProductRepository _productRepository;

  var isLoading = false.obs;
  RxString selectedCategoryName = "All".obs;

  RxList<ProductCategory> productCategories = <ProductCategory>[].obs;

  Future<void> getCategories() async {

    productCategories.clear();

    productCategories.add(ProductCategory(name: "All", slug: "all", url: "all"));

    isLoading(true);
    try {
      var response = await _productRepository.productCategories();
      isLoading(false);

      productCategories.addAll(categoryFromJson(jsonEncode(response.body)));
    } catch (e) {
      logItem(e.toString(), title: "Loading error");
      showSnackBar(title: "Error", message: e.toString());
    }
  }
}

extension on List<ProductCategory> {
  Object? get body => null;
}
