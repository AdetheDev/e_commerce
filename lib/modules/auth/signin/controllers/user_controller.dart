import 'package:get/get.dart';

import 'package:e_commerce_2/data/repository/user_repository.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';


class UserController extends GetxController {
  UserController({
    UserRepository? userRepository,
    LocalStorageHelper? storageHelper,
  })  : _userRepo = userRepository ?? Get.find<UserRepository>(),
        _storageHelper = storageHelper ?? Get.find<LocalStorageHelper>();
  final UserRepository _userRepo;
  final LocalStorageHelper _storageHelper;
  var isLoading = false.obs;

  final currentUser = Rxn<ProfileResponse>();

  Future<ProfileResponse?> getUserProfile({bool useLocal = false}) async {
    try {
      if (useLocal) {
        currentUser.value = await _storageHelper.getUser();
        if (currentUser.value != null) return currentUser.value;
      }
      isLoading(true);
      final profile = await _userRepo.userProfile();   // already a ProfileResponse
      isLoading(false);
      currentUser.value = profile;                     // so "Hi, name" updates
      await _storageHelper.setUser(profile);
      return profile;
    }  catch (e) {
      isLoading(false);
      showSnackBar(title: "Error", message: e.toString());
      return null;
    }
  }
}
