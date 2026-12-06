import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/modules/splash/splash_screen.dart';
import 'package:e_commerce_2/modules/splash/splash_screen_binding.dart';
import 'package:e_commerce_2/modules/auth/signin/signin_screen.dart';
import 'package:e_commerce_2/modules/auth/signin/signin_binding.dart';



abstract class AppPages {
  static const initial = Routes.splash;
  static final pages = <GetPage>[
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
      binding: SplashScreenBinding(),
    ),
    GetPage(
      name: Routes.signin,
      page: () =>  const SigninScreen(),
      binding: SigninBinding(),
    ),/*
    GetPage(
      name: Routes.home,
      page: () => const HomeScreen(),
      binding: HomeViewBinding(),
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsView(),
      binding: SettingsBindings(),
    ),
    GetPage(
      name: Routes.addItem,
      page: () => const AddItemView(),
      binding: AddItemBinding(),
    ),*/
  ];
}
