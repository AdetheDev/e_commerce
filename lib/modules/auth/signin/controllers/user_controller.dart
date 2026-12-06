import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:e_commerce_2/data/repository/user_repository.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';


class UserController extends GetxController {
  final UserRepository _userRepo = UserRepository();
  LocalStorageHelper _storageHelper = LocalStorageHelper();
  var isLoading = false.obs;

  Rx<ProfileResponse?> currentUser = ProfileResponse().obs;

  Future<ProfileResponse?> getUserProfile({bool? useLocal = false}) async {
    try {

      if(useLocal!){
        currentUser.value = await _storageHelper.getUser();

        if(currentUser.value != null) return currentUser.value;
      }

      isLoading(true);
      var response = await _userRepo.userProfile();
      isLoading(false);

      ProfileResponse profile = ProfileResponse.fromJson(response?.body);
      _storageHelper.setUser(profile);

      return profile;
    } catch (e) {
      isLoading(false);
      showSnackBar(title: "Error", message: e.toString());
      return null;
    }
  }
}
