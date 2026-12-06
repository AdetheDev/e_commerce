import 'package:get/get.dart';
import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';

class HomeScreenController extends GetxController {
  final LocalStorageHelper _storageHelper = Get.find<LocalStorageHelper>();

  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await _storageHelper.getAccessToken();
    if (token == null || token.isEmpty) {
      Get.offAllNamed(Routes.signin);
    }
  }
}

