import 'package:e_commerce_2/utils/helpers/shared_preferences_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/routes/app_pages.dart';
import 'package:e_commerce_2/data/api/api_client.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/user_controller.dart';
import 'data/repository/user_repository.dart';
import 'package:e_commerce_2/data/services/local_notification_service.dart';




Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();
  final prefs = await SharedPreferences.getInstance();

  //Register app wide local dependencies
  final prefsHelper = await PreferencesHelper.create();
  Get.put<PreferencesHelper>(prefsHelper, permanent: true);
  Get.lazyPut<LocalStorageHelper>(
        () => LocalStorageHelper(),
    fenix: true,
  );
  Get.lazyPut<ApiClient>(
        () => ApiClient(storageHelper: Get.find<LocalStorageHelper>(), appbaseurl: 'https://dummyjson.com/'),
    fenix: true,
  );
  Get.lazyPut<UserRepository>(
        () => UserRepository(Get.find<ApiClient>()),
    fenix: true,
  );
  Get.put<UserController>(UserController(), permanent: true);
  Get.put<SharedPreferences>(prefs, permanent: true);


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


