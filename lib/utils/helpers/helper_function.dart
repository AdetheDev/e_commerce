import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/modules/auth/signin/signin_screen.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/widgets/bottom_nav.dart';

logItem(dynamic item, {String? title = "Default Log Title"}) {
  if (kDebugMode) {
    print(title);
    print(item);
  }
}

String? validateEmailInput(String email) {
  if (email.isEmpty) return "Email is required";

  if (!isEmailValid(email)) {
    return "Enter a valid email address";
  }
  return null;
}

bool isEmailValid(String email) {
  return RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
  ).hasMatch(email);
}

logout() {
  LocalStorageHelper localStorageHelper = LocalStorageHelper();
  localStorageHelper.clearAll();
  Get.offAll(SigninScreen());
}


void showSnackBar({
  required String title,
  String? message,
  ToastificationType? type = ToastificationType.success,
}) {
  toastification.show(
    title: Text(title),
    description: Text(message ?? ''),
    type: type,
    style: ToastificationStyle.flatColored,
    autoCloseDuration: const Duration(seconds: 4),
    alignment: Alignment.topRight,
    showProgressBar: true,
  );
}
