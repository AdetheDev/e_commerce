import 'package:get/get.dart';
import 'package:e_commerce_2/modules/auth/signup/signup_controller.dart';
import 'package:e_commerce_2/data/repository/auth_repository.dart';

class SignupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SignupController>(
          () => SignupController(Get.find<AuthRepository>()),
    );
  }
}