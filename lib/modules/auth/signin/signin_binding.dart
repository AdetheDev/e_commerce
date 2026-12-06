import 'package:get/get.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/signin_controller.dart';
import 'package:e_commerce_2/data/repository/auth_repository.dart';
import 'package:e_commerce_2/data/api/api_client.dart';

class SigninBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(
          () => AuthRepository(Get.find<ApiClient>()),
    );
    Get.lazyPut<SigninController>(
          () => SigninController(Get.find<AuthRepository>()),
    );
  }
}