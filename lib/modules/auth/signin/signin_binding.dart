import 'package:get/get.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/signin_controller.dart';
import 'package:e_commerce_2/data/repository/auth_repository.dart';

import '../../../data/api/api_client.dart';
import '../../../utils/helpers/local_storage_helper.dart';
import 'controllers/user_controller.dart';


class SigninBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepository>(
          () => AuthRepository(Get.find<ApiClient>()),
    );

    Get.lazyPut<SigninController>(
          () => SigninController(
        Get.find<AuthRepository>(),
        Get.find<LocalStorageHelper>(),
        Get.find<UserController>(),
      ),
    );
  }
}