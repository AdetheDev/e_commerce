import 'package:get/get.dart';
import 'package:e_commerce_2/modules/splash/splash_screen_controller.dart';


class SplashScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashScreenController>(
            () => SplashScreenController());
  }
}