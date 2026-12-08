import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController  extends GetxController{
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
}