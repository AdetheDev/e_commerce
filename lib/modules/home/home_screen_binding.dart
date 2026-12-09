import 'package:e_commerce_2/utils/helpers/shared_preferences_helper.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/modules/home/controllers/home_screen_controller.dart';

import '../../data/api/api_client.dart';
import '../../data/repository/product_repository.dart';
import '../../utils/helpers/shared_preferences_helper.dart';


class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeScreenController>(() => HomeScreenController());
    Get.lazyPut<ProductRepository>(
          () => ProductRepository(
        Get.find<ApiClient>(),
        Get.find<PreferencesHelper>(),
      ),
      fenix: true,
    );
  }
}