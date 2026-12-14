import 'package:get/get.dart';
import 'package:e_commerce_2/modules/order_process/order_process_controller.dart';


class OrderProcessBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderProcessController>(
            () => OrderProcessController());
  }
}