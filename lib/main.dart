import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/routes/app_pages.dart';
import 'package:e_commerce_2/data/api/api_client.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/user_controller.dart';




Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  //Register app wide local dependencies
  Get.put(ApiClient(appbaseurl: 'https://dummyjson.com/'), permanent: true);
  Get.put<LocalStorageHelper>(LocalStorageHelper(), permanent: true);
  Get.put<UserController>(UserController(), permanent: true);


  runApp(e_CommerceApp(
    initialRoute: Routes.splash,
    themeMode: ThemeMode.system,
  ));
}

class e_CommerceApp extends StatelessWidget {
  const e_CommerceApp({
    super.key,
    required this.initialRoute,
    required this.themeMode,
  });

  final String initialRoute;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: ToastificationConfigProvider(
        config: ToastificationConfig(
          alignment: Alignment.center,
          itemWidth: 440,
          animationDuration: Duration(milliseconds: 500),
          blockBackgroundInteraction: false,
        ),
        child: GetMaterialApp(
          title: 'ShopEase',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(),
          darkTheme: ThemeData(),
          themeMode: themeMode,
          initialRoute: initialRoute,
          getPages: AppPages.pages,
        ),
      ),
    );
  }
}


