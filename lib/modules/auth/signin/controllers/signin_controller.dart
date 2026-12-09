import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/modules/auth/signin/controllers/user_controller.dart';
import 'package:e_commerce_2/modules/auth/signin/models/signin_request.dart';
import 'package:e_commerce_2/modules/auth/signin/models/signin_response.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/data/repository/auth_repository.dart';
import '../../../../utils/helpers/helper_function.dart';
import 'package:e_commerce_2/routes/app_routes.dart';

class SigninController  extends GetxController{
  SigninController(this._authRepository, this._storageHelper, this.userController);
  final AuthRepository _authRepository;
  final LocalStorageHelper _storageHelper;
  final UserController userController;

  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;


  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    if (formKey.currentState?.validate() != true) return;

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    isLoading.value = true;
    try {
      final loginRequest = SigninRequest(
      username: username,
      password: password,
    );

    final response = await _authRepository.signIn(loginRequest);
    final token = response.accessToken;

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token missing');
    }

    await _storageHelper.saveAccessToken(token);
    await userController.getUserProfile();

    clearFields();
    Get.offAllNamed(Routes.home);
    } catch (e, stackTrace) {
      debugPrint('Login error: $e');
      debugPrintStack(stackTrace: stackTrace);
      logItem('We are getting error: $e');
      showSnackBar(
      title: 'Error',
      message: e.toString(),
      type: ToastificationType.error,
    );
  } finally {
    isLoading.value = false;
  }
  }

  void clearFields() {
    usernameController.clear();
    passwordController.clear();
  }
}