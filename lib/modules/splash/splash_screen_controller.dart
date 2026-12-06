import 'package:get/get.dart';
import 'package:e_commerce_2/routes/app_routes.dart';

class SplashScreenController extends GetxController {


  @override
  void onInit() {

    super.onInit();
    _checkAuth();
  }

  void _checkAuth() async {
    await Future.delayed( Duration(seconds: 5));
    Get.offAllNamed(Routes.signin);
  }
}