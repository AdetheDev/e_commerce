import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';

import 'package:e_commerce_2/utils/helpers/helper_function.dart';

class LocalStorageHelper {
  final storage = const FlutterSecureStorage();

  static const String userProfile = "user_profile";
  static const String accessToken = "access_token";
  static const String refreshToken = "refresh_token";

  storeItem({required String key, required String value}) async {
    try {
      await storage
          .write(key: key, value: value)
          .then((value) => print("Values saved successfully"));
    } catch (e) {
      logItem(e);
    }
  }

  /*AndroidOptions _getAndroidOptions() =>
      const AndroidOptions(encryptedSharedPreferences: true);*/

  Future<String?> retrieveItem({required String key}) async {
    try {
      return await storage.read(key: key);
    } catch (e) {
      logItem(e);
    }
    return null;
  }

  Future<ProfileResponse?> getUser() async {
    try {
      var userString = await storage.read(key: userProfile);
      ProfileResponse? newThing = ProfileResponse.fromJson(
        jsonDecode(userString!.trim()),
      );
      return newThing;
    } catch (e) {
      logItem(e);
    }
    return null;
  }

  Future<void> setUser(ProfileResponse user) async {
    try {
      await storeItem(key: userProfile, value: jsonEncode(user));
    } catch (e) {
      logItem(e.toString());
    }
  }

  Future<void> setAccessToken(String token) async{
    await storeItem(key: accessToken, value: token);
  }

  Future<String?> getAccessToken() async{
    try {
      return await retrieveItem(key: accessToken);
    }catch(e){
      logItem(e.toString());
    }
  }

  Future<void> clearAll() async {
    try {
      await storage.deleteAll();
    } catch (e) {
      logItem(e);
    }
  }
}
