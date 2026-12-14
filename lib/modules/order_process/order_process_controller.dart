import 'package:get/get.dart';
import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/data/services/local_notification_service.dart';
import 'package:e_commerce_2/modules/screens/order/order_controller.dart';

class OrderProcessController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _finishProcessing();
  }

  // Waits 2 seconds ("processing"), then notifies and opens the success screen.
  void _finishProcessing() async {
    await Future.delayed(const Duration(seconds: 2));

    final order = Get.find<OrderController>().latest;
    if (order != null) {
      LocalNotificationService.instance
          .showOrderPlaced(order.id, '\$${order.total.toStringAsFixed(2)}');
    }
    // offNamed replaces only this screen, so Home stays underneath.
    Get.offNamed(Routes.orderSuccess);
  }
}
