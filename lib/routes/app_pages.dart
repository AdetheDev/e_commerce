import 'package:e_commerce_2/modules/order_process/order_process_binding.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/modules/splash/splash_screen.dart';
import 'package:e_commerce_2/modules/splash/splash_screen_binding.dart';
import 'package:e_commerce_2/modules/auth/signin/signin_screen.dart';
import 'package:e_commerce_2/modules/auth/signin/signin_binding.dart';
import 'package:e_commerce_2/modules/auth/signup/signup_screen.dart';
import '../modules/auth/signup/signup_binding.dart';
import '../modules/home/home_screen.dart';
import 'package:e_commerce_2/modules/screens/forgot_password/forgot_password_screen.dart';
import '../modules/home/home_screen_binding.dart';
import '../modules/screens/forgot_password/forgot_password_binding.dart';
import 'package:e_commerce_2/modules/screens/product_details_screen.dart';
import 'package:e_commerce_2/modules/screens/checkout_screen.dart';
import 'package:e_commerce_2/modules/screens/order/order_success_screen.dart';
import 'package:e_commerce_2/modules/screens/order/order_details_screen.dart';
import '../modules/order_process/order_process_screen.dart';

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
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeScreen(),
      binding: HomeScreenBinding(),
    ),
    GetPage(
      name: Routes.signup,
      page: () => const SignupScreen(),
      binding: SignupBinding(),
    ),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: Routes.productDetails,
      page: () => const ProductDetailsScreen(),
    ),
    GetPage(
      name: Routes.checkout,
      page: () => const CheckoutScreen(),
    ),
    GetPage(
      name: Routes.orderSuccess,
      page: () => const OrderSuccessScreen(),
    ),
    GetPage(
      name: Routes.orderDetails,
      page: () => const OrderDetailsScreen(),
    ),
    GetPage(
      name: Routes.orderProcess,
      page: () => const OrderProcessScreen(),
      binding: OrderProcessBinding(),
    ),
  ];
}
