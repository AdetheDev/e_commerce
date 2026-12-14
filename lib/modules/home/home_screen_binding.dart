import 'package:e_commerce_2/utils/helpers/shared_preferences_helper.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/modules/home/controllers/home_screen_controller.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';

import '../../data/api/api_client.dart';
import '../../data/repository/product_repository.dart';
//import 'package:e_commerce_2/modules/screens/order/orders_controller.dart';


class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeScreenController>(() => HomeScreenController());
    // The cart is a tab inside HomeScreen, so it is registered here,
    // not in a binding of its own (a tab is not opened through a route).
    Get.lazyPut<CartScreenController>(() => CartScreenController(), fenix: true);
    Get.lazyPut<ProductRepository>(
          () => ProductRepository(
        Get.find<ApiClient>(),
        Get.find<PreferencesHelper>(),
      ),
      fenix: true,
    );
    //Get.lazyPut<OrdersController>(() => OrdersController(), fenix: true);
  }
}