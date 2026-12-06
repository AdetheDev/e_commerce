import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:e_commerce_2/modules/splash/splash_screen_controller.dart';

class SplashScreen extends GetView<SplashScreenController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensures SplashController is instantiated when SplashView builds
    controller;
    return Scaffold(
      body: Center(
        child: FlutterLogo(
          size: 100,
          style: FlutterLogoStyle.markOnly
        )
      ),
    );
  }
}