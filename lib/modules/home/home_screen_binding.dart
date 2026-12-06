import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/modules/home/controllers/home_screen_controller.dart';


class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeScreenController>(() => HomeScreenController());
  }
}