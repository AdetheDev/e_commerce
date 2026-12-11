# ShopEase — Switching to Dio and Splitting Local Storage

**Goal**

1. Replace GetX's `GetConnect` HTTP client with **Dio**.
2. Store **sensitive** data (tokens, user profile) in **flutter_secure_storage**, and **non-sensitive** data (cart, cached products/categories) in **shared_preferences**.

**Written against:** the working copy on 9 Dec 2026, after commit `4ff7f39`. Package versions in `pubspec.lock`: dio 5.11.1, shared_preferences 2.5.6, flutter_secure_storage 11.2.0.

**This guide changes no code.** Every snippet below is a sample for you to type or adapt.

---

## Progress so far (updated 10 Dec 2026)

Most of the migration went into commit `27991a8` (9 Dec 2026, 22:55). The project log entries CL-025 to CL-030 explain each change and why it was made. This table shows where each step of this guide stands.

| Step | Status | Notes |
|---|---|---|
| 3.1 Packages | ✅ Done | dio, shared_preferences and flutter_secure_storage are in `pubspec.yaml`. `get_storage` is still listed and `GetStorage.init()` still runs, though nothing uses it. |
| 3.2 AndroidManifest `allowBackup` | ❌ Not done | |
| 4 Endpoint paths | ✅ Done | `productsByCategory` now starts with `/`; `refresh` added. |
| 5.1 Secure storage helper | ✅ Done | It also has a `saveAccessToken()` that sign-in uses; it writes the same key as `setTokens()`. |
| 5.2 Preferences helper | ✅ Done | The file is named `shared_preferences_helper.dart`, not `preferences_helper.dart`. |
| 6.1 ApiException | ✅ Done | The file is named `api_exceptions.dart`. The server's own error message is still not used (`data` is read but ignored). |
| 6.2 AuthInterceptor | ⚠️ Different | It was not written. `ApiClient` has an inline interceptor that reads a `token` field, but **nothing ever sets that field**, so no request carries the token (ISS-47). |
| 6.3 ApiClient on Dio | ✅ Done | `appbaseurl`, `storageHelper` and `post(auth:)` are accepted but not used. |
| 7 Repositories return models | ✅ Done | Product caching works as described. |
| 8.1 `main.dart` | ✅ Done | A `SharedPreferences` instance is also registered but not used. |
| 8.2 / 8.3 Bindings | ✅ Done | Sign-up relies on the `AuthRepository` that sign-in registered. |
| 9.1 SigninController | ✅ Done | |
| 9.2 SignupController | ❌ Not done | It passes the token string to `SigninResponse.fromJson`, which throws (ISS-48). |
| 9.3 UserController | ❌ Not done | It still reads `response.body`, and `ProfileResponse` has a generated `get body => null`, so the profile never loads (ISS-46). |
| 9.4 / 9.5 Product and category controllers | 🔧 In progress | Committed with generated `.body` getters, so Home showed no products (ISS-45). Being fixed in the working copy; see ISS-49 for what is still wrong there. |
| 9.6 Pull-to-refresh | ❌ Not done | |
| 10 `logout()` | ✅ Done (CL-023) | It does not clear a cart yet, because there is no cart controller. |
| 11 Cart in shared_preferences | ❌ Not done | The cart screens are static (CL-021). |
| 12 Stay signed in (splash) | ❌ Not done | |
| 13 Clean-up | ❌ Not done | |

**Lesson from steps 9.3 to 9.5:** when a repository's return type changed, Android Studio's quick fix "Create extension getter" was used to silence the `.body` errors. It compiled, but every `.body` returned `null` at run time. Update callers by hand instead (CL-029).

---

## 0. Before you start

1. **Commit what you have now.** You have uncommitted edits in 13 files under `lib/`. Commit them first so the migration can be reviewed (and undone) as one change:
   ```
   git add -A
   git commit -m "WIP before Dio migration"
   git checkout -b feature/dio-storage
   ```
2. Do the steps **in order**. The app should compile after steps 3, 6, 8 and 11; run `flutter analyze` at each of those checkpoints.
3. Your workflow rule: after each step, add a change-log entry (CL-019, CL-020, …) to `docs/project_log/content.js` and rebuild the Word file.

---

## 1. How it works today

```
Controller ──► Repository ──► ApiClient (extends GetConnect) ──► dummyjson.com
    │                               │
    │                               └── LocalStorageHelper()  (new copy, reads token)
    └── reads response.body (GetConnect Response)
```

| Where | What happens today | Problem |
|---|---|---|
| `lib/data/api/api_client.dart` | `class ApiClient extends GetConnect`; methods `getRequest`, `postRequest`, `putRequest`, `deleteRequest`, `postUploadRequest` return GetConnect `Response?` | The HTTP client is tied to GetX. Status codes are checked by hand in each method and inconsistently: GET returns 404/500 as if they worked (ISS-25), POST turns every 400 into "Invalid Authentication" (ISS-04), and a 500 logs the user out (ISS-05). |
| `api_client.dart:8` | `final LocalStorageHelper localStorageHelper = LocalStorageHelper();` | Makes its own storage object instead of using the shared one. |
| `lib/data/repository/*.dart` | Each repository does `ApiClient apiClient = ApiClient(appbaseurl: ...)` | **Four** separate API clients exist (one in `main.dart`, one per repository). The one in `main.dart` is never used (ISS-09). |
| `main.dart:24` vs `end_points.dart:2` | Base URL `https://dummyjson.com/` vs `https://dummyjson.com` | Two different base URLs. |
| `end_points.dart:9` | `productsByCategory = "products/category"` (no leading `/`) | Broken URL (ISS-13). With Dio it becomes `https://dummyjson.comproducts/category`. Dio joins `baseUrl + path` as plain text. |
| Controllers | `response!.body`, `ProductListResponse.fromJson(response!.body)` | Each controller has to know the client's response type. |
| `lib/utils/helpers/local_storage_helper.dart` | Everything goes to secure storage. `SharedPreferences` is wired in but never used. | Nowhere to keep the cart or a cache. |
| `main.dart:20–27` | `GetStorage.init()`, `SharedPreferences.getInstance()` (result thrown away), `Get.put(SharedPreferences, permanent: true)` | `get_storage` is not used anywhere else. The last line registers the **class itself** (a `Type`), not a preferences instance; `Get.find<SharedPreferences>()` would fail. |
| `helper_function.dart:32` | `logout()` makes a new `LocalStorageHelper()`, does not wait for `clearAll()`, then `Get.offAll(SigninScreen())` | Navigation can run before storage is cleared; the sign-in screen opens without its binding (ISS-06). |

## 2. How it will work

```
Controller ──► Repository ──► ApiClient (wraps one Dio) ──► dummyjson.com
                  │                 ├── AuthInterceptor  → adds Bearer token, refreshes on 401
                  │                 ├── LogInterceptor   → debug builds only
                  │                 └── throws ApiException (one error type, with a readable message)
                  │
                  └── PreferencesHelper (shared_preferences): cached products/categories

LocalStorageHelper (flutter_secure_storage): access token, refresh token, user profile
PreferencesHelper  (shared_preferences):     cart, API cache
CartController     : keeps the cart in memory, saves it to PreferencesHelper on every change
```

**Repositories return models**, not raw responses. Controllers never see Dio, and changing the HTTP library later would only touch `ApiClient`.

### What goes where

| Data | Storage | Why |
|---|---|---|
| Access token, refresh token | **Secure storage** | Anyone holding these can act as the user. |
| User profile (`/auth/me`) | **Secure storage** | DummyJSON's profile includes address, phone, bank card, IBAN, SSN and crypto wallet. That is personal data. |
| Cart items (id, title, price, thumbnail, qty) | **shared_preferences** | Public product data; needs to survive restarts; read often. |
| Cached product list / categories | **shared_preferences** | Public data; lets the home screen open instantly and work offline. |
| Settings (theme, language, onboarding seen) | **shared_preferences** | Not sensitive. |
| Passwords | **Nowhere** | Never store the password; the refresh token replaces it. |

> Rule of thumb: if a stranger reading the value could log in as the user or learn private facts about them, it goes in secure storage. Everything else goes in shared_preferences.

### Files at a glance

| # | File | Action |
|---|---|---|
| 3 | `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml` | Edit |
| 4 | `lib/utils/end_points.dart` | Edit |
| 5 | `lib/utils/helpers/local_storage_helper.dart` | Rewrite (secure only) |
| 5 | `lib/utils/helpers/preferences_helper.dart` | **New** |
| 6 | `lib/data/api/api_exception.dart` | **New** |
| 6 | `lib/data/api/auth_interceptor.dart` | **New** |
| 6 | `lib/data/api/api_client.dart` | Rewrite (Dio) |
| 7 | `lib/data/repository/auth_repository.dart`, `user_repository.dart`, `product_repository.dart` | Rewrite |
| 8 | `lib/main.dart` | Edit |
| 8 | `lib/modules/auth/signin/signin_binding.dart`, `lib/modules/auth/signup/signup_binding.dart` | Edit |
| 9 | `signin_controller.dart`, `signup_controller.dart`, `user_controller.dart`, `product_list_controller.dart`, `product_category_controllers.dart` | Edit |
| 9 | `lib/modules/home/home_screen.dart` (pull-to-refresh only) | Edit |
| 10 | `lib/utils/helpers/helper_function.dart` (`logout`) | Edit |
| 11 | `lib/modules/cart/models/cart_item.dart`, `lib/modules/cart/controllers/cart_controller.dart` | **New** |
| 12 | `lib/modules/splash/splash_screen_controller.dart` | Optional edit |

---

## 3. Packages and Android setup

### 3.1 `pubspec.yaml`

The three packages you need are already there. Remove `get_storage`, because shared_preferences now covers what it would do:

```yaml
dependencies:
  # ...
  get: ^4.7.3                       # keep: still used for state + routing
  dio: ^5.11.1                      # keep
  shared_preferences: ^2.5.6        # keep
  flutter_secure_storage: ^11.2.0   # keep
  # get_storage: ^2.1.1             # REMOVE
```

Then run `flutter pub get`.

> Keep the `get` package. Only GetX's **HTTP** part (`GetConnect`) is being removed; `GetxController`, `Obx`, `Get.find` and routing stay.

### 3.2 `android/app/src/main/AndroidManifest.xml`

Add `android:allowBackup="false"` to the `<application>` tag:

```xml
<application
    android:label="e_commerce_2"
    android:name="${applicationName}"
    android:icon="@mipmap/ic_launcher"
    android:allowBackup="false">
```

**Why:** Android backs up app data to Google Drive by default. The secure-storage values are restored onto the new phone, but the encryption key is not, because it lives in the phone's hardware keystore. Reading them then crashes with `InvalidKeyException: Failed to unwrap key`. The flutter_secure_storage README recommends this setting.

> flutter_secure_storage 11 needs Android `minSdk` 24. Your `build.gradle.kts` uses `flutter.minSdkVersion`, which is 24 on your Flutter version, so no change is needed. If you ever see a minSdk build error, that is the cause.

---

## 4. `lib/utils/end_points.dart` — fix the paths

Dio builds a URL by sticking `baseUrl` and `path` together as text. So: **no slash at the end of `baseUrl`, and a slash at the start of every path.**

```dart
class ApiEndpoints {
  static const String baseUrl = 'https://dummyjson.com';   // no trailing slash

  // Auth
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';            // NEW: used by AuthInterceptor
  static const String profile = '/auth/me';

  // Products
  static const String productCategories = '/products/categories';
  static const String products = '/products';
  static const String productsByCategory = '/products/category';   // FIX: leading slash (ISS-13)
}
```

---

## 5. Storage

### 5.1 `lib/utils/helpers/local_storage_helper.dart` — secure storage only

Replace the whole file. It keeps the class name `LocalStorageHelper`, so existing `Get.find<LocalStorageHelper>()` calls still work. Changes from today:

- It holds **only** sensitive data.
- It saves the **refresh token** too (needed for automatic re-login).
- No `print`s (ISS-29), and no forced `!` that could crash.

```dart
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';

/// SENSITIVE data only: tokens and the signed-in user's profile.
/// Encrypted by the OS (Android Keystore / iOS Keychain).
/// Cart, cache and settings belong in PreferencesHelper instead.
class LocalStorageHelper {
  LocalStorageHelper({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _accessToken = 'access_token';
  static const String _refreshToken = 'refresh_token';
  static const String _userProfile = 'user_profile';

  // ---- tokens
  Future<void> setTokens({required String accessToken, String? refreshToken}) async {
    await _storage.write(key: _accessToken, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshToken, value: refreshToken);
    }
  }

  Future<String?> getAccessToken() => _read(_accessToken);
  Future<String?> getRefreshToken() => _read(_refreshToken);

  // ---- user profile
  Future<void> setUser(ProfileResponse user) =>
      _storage.write(key: _userProfile, value: jsonEncode(user.toJson()));

  Future<ProfileResponse?> getUser() async {
    final raw = await _read(_userProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return ProfileResponse.fromJson(jsonDecode(raw));
    } catch (e) {
      logItem(e, title: 'Saved profile could not be read');
      return null;
    }
  }

  // ---- logout
  Future<void> clearAll() => _storage.deleteAll();

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      logItem(e, title: 'Secure storage read failed');
      return null;
    }
  }
}
```

**What was removed and why**

| Removed | Reason |
|---|---|
| `SharedPreferences? _prefs` and the `prefs` getter | Preferences move to their own class (5.2). Mixing both in one class makes it easy to save a token in the wrong place. |
| `storeItem` / `retrieveItem` (public, any key) | A general "store anything" method invites putting non-sensitive data here. Each value now has its own named method. |
| `setAccessToken` | Replaced by `setTokens(accessToken:, refreshToken:)`. Update callers in step 9. |
| Commented-out `AndroidOptions(encryptedSharedPreferences: true)` | Deprecated since flutter_secure_storage 10; the default is now the recommended option. |

### 5.2 `lib/utils/helpers/preferences_helper.dart` — NEW, non-sensitive storage

This uses `SharedPreferencesWithCache`. The shared_preferences README says the old `SharedPreferences.getInstance()` API "will be deprecated in the future". The new class reads values instantly from memory and writes them to disk in the background.

```dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// NON-SENSITIVE data only: cart, cached API responses, simple settings.
/// Stored in plain text. Never put tokens, passwords or the profile here.
class PreferencesHelper {
  PreferencesHelper._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  // Every key this app uses. Adding a key? Add it here too, or reads return null.
  static const String cartKey = 'cart_items';
  static const String productsCacheKey = 'cache_products';
  static const String categoriesCacheKey = 'cache_categories';
  static const Set<String> _allKeys = {cartKey, productsCacheKey, categoriesCacheKey};

  /// Call once in main() before runApp.
  static Future<PreferencesHelper> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: _allKeys),
    );
    return PreferencesHelper._(prefs);
  }

  // ---------------- cart ----------------
  List<Map<String, dynamic>> readCart() {
    final raw = _prefs.getString(cartKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveCart(List<Map<String, dynamic>> items) =>
      _prefs.setString(cartKey, jsonEncode(items));

  Future<void> clearCart() => _prefs.remove(cartKey);

  // ---------------- cache with a timestamp ----------------
  Future<void> writeCache(String key, Object? json) => _prefs.setString(
        key,
        jsonEncode({'savedAt': DateTime.now().millisecondsSinceEpoch, 'data': json}),
      );

  /// Returns the cached JSON, or null if there is none or it is older than [maxAge].
  /// Leave [maxAge] null to accept any age (used as an offline fallback).
  dynamic readCache(String key, {Duration? maxAge}) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    final entry = jsonDecode(raw) as Map<String, dynamic>;
    final savedAt = DateTime.fromMillisecondsSinceEpoch(entry['savedAt'] as int);
    if (maxAge != null && DateTime.now().difference(savedAt) > maxAge) return null;
    return entry['data'];
  }

  Future<void> clearCache() async {
    await _prefs.remove(productsCacheKey);
    await _prefs.remove(categoriesCacheKey);
  }
}
```

**Notes**

- `readCart` and `readCache` are **not** `async`. `SharedPreferencesWithCache` keeps a copy in memory, so they return immediately. Only writes are `Future`s.
- The cache stores the **raw JSON** from the API plus the time it was saved. The existing `fromJson` constructors rebuild the models, so no model needs changing.
- shared_preferences is meant for small values. The `/products` response (30 items) is about 40 KB, which is fine. For thousands of products you would switch to a file or a database (Hive, Isar or sqflite).

---

## 6. The Dio client

### 6.1 `lib/data/api/api_exception.dart` — NEW

One error type for the whole app. It always has a readable `message`, and it uses the **server's own message** when there is one (DummyJSON returns `{"message": "Invalid credentials"}`).

```dart
import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// True when the server was never reached (offline, timeout).
  bool get isNetworkError => statusCode == null;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('The server took too long to respond. Please try again.');
      case DioExceptionType.connectionError:
        return ApiException('No internet connection. Check your network and try again.');
      case DioExceptionType.cancel:
        return ApiException('Request cancelled.');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final data = e.response?.data;
        final serverMessage = data is Map ? data['message']?.toString() : null;
        return ApiException(serverMessage ?? 'Request failed ($code).', statusCode: code);
      default:
        return ApiException('Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => message; // so a toast shows "Invalid credentials", not "Exception: ..."
}
```

**Why this fixes ISS-04, ISS-05 and ISS-25:** by default Dio treats **any status outside 200–299 as an error** and throws a `DioException` of type `badResponse`. You no longer check `statusCode` in each method; there is one place (above) that turns every failure into a clear message. A 500 no longer logs the user out, and a 404 on GET is no longer treated as success.

### 6.2 `lib/data/api/auth_interceptor.dart` — NEW

An **interceptor** is code Dio runs around every request. This one:

1. adds `Authorization: Bearer <token>` to every request (unless the request says `skipAuth`), and
2. when the server answers **401** (token expired), asks DummyJSON for a new token with the saved **refresh token**, saves it, and **repeats the original request once**. If that fails, it logs the user out.

`QueuedInterceptor` handles one error at a time. If three requests fail with 401 together, the token is refreshed **once** and the other two reuse it.

```dart
import 'package:dio/dio.dart';

import 'package:e_commerce_2/utils/end_points.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this.storage, required this.onSessionExpired});

  final LocalStorageHelper storage;
  final Future<void> Function() onSessionExpired;

  // Separate Dio with NO interceptors, so the refresh call can't loop back into this class.
  final Dio _plainDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra['skipAuth'] != true) {
      final token = await storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final isUnauthorised = err.response?.statusCode == 401;
    final alreadyRetried = options.extra['retried'] == true;
    final isPublicCall = options.extra['skipAuth'] == true;

    if (!isUnauthorised || alreadyRetried || isPublicCall) {
      return handler.next(err); // not our job: pass the error on
    }

    final newToken = await _refreshAccessToken();
    if (newToken == null) {
      await onSessionExpired(); // refresh failed → log out
      return handler.next(err);
    }

    options.headers['Authorization'] = 'Bearer $newToken';
    options.extra['retried'] = true;
    try {
      final response = await _plainDio.fetch(options); // repeat the original request
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<String?> _refreshAccessToken() async {
    final refreshToken = await storage.getRefreshToken();
    if (refreshToken == null) return null;
    try {
      final res = await _plainDio.post(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken, 'expiresInMins': 60},
      );
      final access = res.data['accessToken'] as String?;
      if (access == null) return null;
      await storage.setTokens(
        accessToken: access,
        refreshToken: res.data['refreshToken'] as String?,
      );
      return access;
    } on DioException {
      return null;
    }
  }
}
```

### 6.3 `lib/data/api/api_client.dart` — REWRITE

Replace the whole file. The class keeps the name `ApiClient` but no longer extends `GetConnect`. It wraps a single `Dio` and returns **decoded JSON** (`response.data`), so callers never touch Dio types.

```dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:e_commerce_2/data/api/api_exception.dart';
import 'package:e_commerce_2/data/api/auth_interceptor.dart';
import 'package:e_commerce_2/utils/end_points.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';

class ApiClient {
  ApiClient({
    required LocalStorageHelper storage,
    required Future<void> Function() onSessionExpired,
    Dio? dio, // lets tests pass in a fake
  }) : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: {'Content-Type': 'application/json'},
            )) {
    _dio.interceptors.add(
      AuthInterceptor(storage: storage, onSessionExpired: onSessionExpired),
    );
    if (kDebugMode) {
      // Logs method, URL and status code. Bodies and headers are left out so the
      // password and the token never reach the log (fixes ISS-29 for network logs).
      _dio.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        logPrint: (o) => debugPrint(o.toString()),
      ));
    }
  }

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: query));

  /// [auth] false = do not attach a token (login, refresh, sign-up).
  Future<dynamic> post(String path, {Object? data, bool auth = true}) =>
      _send(() => _dio.post(path, data: data, options: Options(extra: {'skipAuth': !auth})));

  Future<dynamic> put(String path, {Object? data}) =>
      _send(() => _dio.put(path, data: data));

  Future<dynamic> delete(String path) => _send(() => _dio.delete(path));

  Future<dynamic> upload(String path, {required List<int> bytes, String filename = 'avatar.png'}) {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    return _send(() => _dio.post(path, data: form));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data; // already decoded JSON (Map or List)
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
```

**Old → new method names**

| Old (`GetConnect`) | New (`Dio`) | Difference |
|---|---|---|
| `getRequest(url: x)` → `Response?` | `get(x)` → JSON | Errors throw `ApiException` instead of being returned. |
| `postRequest(url: x, data: m)` | `post(x, data: m)` | `auth: false` for public calls. |
| `putRequest`, `deleteRequest` | `put`, `delete` | — |
| `postUploadRequest(url:, image:)` | `upload(path, bytes:)` | The old one set `Content-Type: multipart/form-data` by hand **without the boundary**, so servers could not read the file. It also sent no token (ISS-27). Dio sets the header correctly by itself, and the interceptor adds the token. |
| `response.body` | the return value itself | — |
| `response.statusCode` checks | gone | Handled in `ApiException.fromDio`. |

---

## 7. Repositories — take the client in, return models out

Each repository **receives** the shared `ApiClient` through its constructor (no more `ApiClient(appbaseurl: ...)` inside), and returns a model. They no longer extend `GetxService`; a plain class is enough for `Get.put`. Remove the `package:get/get_connect/...` and `rx_disposable.dart` imports.

### 7.1 `lib/data/repository/auth_repository.dart`

```dart
import 'package:e_commerce_2/data/api/api_client.dart';
import 'package:e_commerce_2/modules/auth/signin/models/signin_request.dart';
import 'package:e_commerce_2/modules/auth/signin/models/signin_response.dart';
import 'package:e_commerce_2/utils/end_points.dart';

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<SigninResponse> signIn(SigninRequest body) async {
    final json = await _api.post(ApiEndpoints.login, data: body.toJson(), auth: false);
    return SigninResponse.fromJson(json);
  }
}
```

The odd `new(ApiClient find);` line goes away. The parameter is now actually stored and used (ISS-09).

### 7.2 `lib/data/repository/user_repository.dart`

```dart
import 'package:e_commerce_2/data/api/api_client.dart';
import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';
import 'package:e_commerce_2/utils/end_points.dart';

class UserRepository {
  UserRepository(this._api);
  final ApiClient _api;

  Future<ProfileResponse> userProfile() async {
    final json = await _api.get(ApiEndpoints.profile);
    return ProfileResponse.fromJson(json);
  }
}
```

### 7.3 `lib/data/repository/product_repository.dart` — with caching

Products and categories are cached in shared_preferences for 30 minutes. When the phone is offline, the last saved copy is shown instead of an error.

```dart
import 'package:e_commerce_2/data/api/api_client.dart';
import 'package:e_commerce_2/data/api/api_exception.dart';
import 'package:e_commerce_2/modules/home/models/product_category.dart';
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/utils/end_points.dart';
import 'package:e_commerce_2/utils/helpers/preferences_helper.dart';

class ProductRepository {
  ProductRepository(this._api, this._prefs);
  final ApiClient _api;
  final PreferencesHelper _prefs;

  static const Duration _cacheAge = Duration(minutes: 30);

  Future<List<Products>> productList({bool forceRefresh = false}) async {
    final json = await _cachedGet(
      ApiEndpoints.products, PreferencesHelper.productsCacheKey, forceRefresh);
    return ProductListResponse.fromJson(json).products ?? [];
  }

  Future<List<ProductCategory>> productCategories({bool forceRefresh = false}) async {
    final json = await _cachedGet(
      ApiEndpoints.productCategories, PreferencesHelper.categoriesCacheKey, forceRefresh);
    return (json as List).map((e) => ProductCategory.fromJson(e)).toList();
  }

  // Filtered lists change with every tap, so they are not cached.
  Future<List<Products>> productsByCategory(String slug) async {
    final json = await _api.get('${ApiEndpoints.productsByCategory}/$slug');
    return ProductListResponse.fromJson(json).products ?? [];
  }

  /// 1. fresh cache → use it   2. else download and save   3. offline → any old cache
  Future<dynamic> _cachedGet(String path, String cacheKey, bool forceRefresh) async {
    if (!forceRefresh) {
      final fresh = _prefs.readCache(cacheKey, maxAge: _cacheAge);
      if (fresh != null) return fresh;
    }
    try {
      final json = await _api.get(path);
      await _prefs.writeCache(cacheKey, json);
      return json;
    } on ApiException catch (e) {
      final stale = _prefs.readCache(cacheKey); // any age
      if (e.isNetworkError && stale != null) return stale;
      rethrow;
    }
  }
}
```

The old `categoryFromJson(jsonEncode(response!.body))` encoded JSON back to text only to decode it again. The `map(ProductCategory.fromJson)` above skips that round trip.

---

## 8. Registering everything — `main.dart` and bindings

### 8.1 `lib/main.dart`

**Order matters.** Storage must exist before the API client, and the API client before the repositories. Controllers call `Get.find` when they are created, so they come last.

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/data/api/api_client.dart';
import 'package:e_commerce_2/data/repository/auth_repository.dart';
import 'package:e_commerce_2/data/repository/product_repository.dart';
import 'package:e_commerce_2/data/repository/user_repository.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/user_controller.dart';
import 'package:e_commerce_2/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce_2/routes/app_pages.dart';
import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/utils/helpers/preferences_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Storage
  final secure = Get.put<LocalStorageHelper>(LocalStorageHelper(), permanent: true);
  final prefs = Get.put<PreferencesHelper>(await PreferencesHelper.create(), permanent: true);

  // 2. One HTTP client for the whole app
  final api = Get.put<ApiClient>(
    ApiClient(storage: secure, onSessionExpired: logout),
    permanent: true,
  );

  // 3. Repositories (one of each, shared)
  Get.put<AuthRepository>(AuthRepository(api), permanent: true);
  Get.put<UserRepository>(UserRepository(api), permanent: true);
  Get.put<ProductRepository>(ProductRepository(api, prefs), permanent: true);

  // 4. App-wide controllers
  Get.put<UserController>(UserController(), permanent: true);
  Get.put<CartController>(CartController(), permanent: true); // step 11

  runApp(e_CommerceApp(initialRoute: Routes.splash, themeMode: ThemeMode.system));
}
// e_CommerceApp class unchanged
```

**Delete from `main.dart`:**

| Line | Why |
|---|---|
| `import 'package:get_storage/get_storage.dart';` and `await GetStorage.init();` | Package removed. |
| `import 'package:shared_preferences/shared_preferences.dart';` and `await SharedPreferences.getInstance();` | `PreferencesHelper.create()` does this now. |
| `import 'package:dio/dio.dart';` | Only `ApiClient` needs Dio. |
| `Get.put(ApiClient(appbaseurl: 'https://dummyjson.com/'), permanent: true);` | Replaced by step 2 above. |
| `Get.put(SharedPreferences, permanent: true);` | Registered the class name, not an instance (bug). |

> `Get.put` returns the object it registered, so `final api = Get.put(...)` hands it straight to the next line.
>
> If you want step 8 to compile before writing the cart, leave the `CartController` lines out until step 11.

### 8.2 `lib/modules/auth/signin/signin_binding.dart`

The repository is now registered in `main.dart`, so the binding only creates the controller and gives it the repository:

```dart
import 'package:get/get.dart';

import 'package:e_commerce_2/data/repository/auth_repository.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/signin_controller.dart';

class SigninBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SigninController>(() => SigninController(Get.find<AuthRepository>()));
  }
}
```

### 8.3 `lib/modules/auth/signup/signup_binding.dart`

Same change: delete the `Get.lazyPut<AuthRepository>(...)` block, and remove the `api_client.dart` import.

```dart
Get.lazyPut<SignupController>(() => SignupController(Get.find<AuthRepository>()));
```

**Checkpoint:** `flutter analyze`. The remaining errors should all be in the controllers (step 9).

---

## 9. Controllers

### 9.1 `lib/modules/auth/signin/controllers/signin_controller.dart`

Replace the top of the class (the fields and `new(...)` line):

```dart
class SigninController extends GetxController {
  SigninController(this._authRepository); // real constructor; replaces `new(AuthRepository find);`

  final AuthRepository _authRepository;
  final LocalStorageHelper _storage = Get.find<LocalStorageHelper>();
  final UserController userController = Get.find<UserController>();
  // formKey, text controllers, isLoading, onClose: unchanged
```

Replace the `try / catch / finally` in `login()`:

```dart
    isLoading.value = true;
    try {
      final result = await _authRepository.signIn(
        SigninRequest(username: username, password: password),
      );

      final token = result.accessToken;
      if (token == null || token.isEmpty) {
        throw ApiException('Authentication token missing');
      }

      await _storage.setTokens(accessToken: token, refreshToken: result.refreshToken);
      await userController.getUserProfile();

      clearFields();
      Get.offAllNamed(Routes.home);
    } on ApiException catch (e) {
      // e.message is the server's own text, e.g. "Invalid credentials"
      showSnackBar(title: 'Sign-in failed', message: e.message, type: ToastificationType.error);
    } catch (e, stackTrace) {
      debugPrint('Login error: $e');
      debugPrintStack(stackTrace: stackTrace);
      showSnackBar(title: 'Error', message: 'Something went wrong.', type: ToastificationType.error);
    } finally {
      isLoading.value = false;
    }
```

Add `import 'package:e_commerce_2/data/api/api_exception.dart';`. Remove the `signin_response.dart` import if nothing else uses it (the repository returns `SigninResponse` now).

**Before → after:** `response?.body` and `SigninResponse.fromJson(responseData)` are gone (the repository does that), and the **refresh token is now saved** too.

### 9.2 `lib/modules/auth/signup/signup_controller.dart`

Its `login()` is a copy of the sign-in one, so make the same edits as 9.1: add the constructor, replace `setAccessToken`, catch `ApiException`. The real "create account" call (`POST /users/add`) is separate work, tracked as ISS-30.

### 9.3 `lib/modules/auth/signin/controllers/user_controller.dart`

```dart
class UserController extends GetxController {
  final UserRepository _userRepo = Get.find<UserRepository>();         // was: UserRepository()
  final LocalStorageHelper _storage = Get.find<LocalStorageHelper>();  // was: LocalStorageHelper()
  final isLoading = false.obs;

  Rx<ProfileResponse?> currentUser = ProfileResponse().obs;

  Future<ProfileResponse?> getUserProfile({bool useLocal = false}) async {
    if (useLocal) {
      final saved = await _storage.getUser();
      if (saved != null) {
        currentUser.value = saved;
        return saved;
      }
    }

    isLoading(true);
    try {
      final profile = await _userRepo.userProfile();
      await _storage.setUser(profile);   // now awaited (ISS-07)
      currentUser.value = profile;       // now assigned (ISS-08)
      return profile;
    } on ApiException catch (e) {
      showSnackBar(title: 'Error', message: e.message, type: ToastificationType.error);
      return null;
    } finally {
      isLoading(false);
    }
  }
}
```

The parameter becomes `bool useLocal = false` instead of `bool? useLocal` with `useLocal!`, so it can't be null. Add imports for `api_exception.dart` and `package:toastification/toastification.dart`.

### 9.4 `lib/modules/home/controllers/product_list_controller.dart`

```dart
class ProductListController extends GetxController {
  final ProductRepository _repo = Get.find<ProductRepository>(); // was: ProductRepository()

  final isLoading = false.obs;
  final RxString selectedCategoryName = 'All'.obs;
  final RxList<Products> products = <Products>[].obs;

  Future<void> getAllProducts({bool forceRefresh = false}) =>
      _load(() => _repo.productList(forceRefresh: forceRefresh));

  Future<void> getProductsByCategory(String slug) =>
      _load(() => _repo.productsByCategory(slug));

  Future<void> _load(Future<List<Products>> Function() fetch) async {
    isLoading(true);
    try {
      products.assignAll(await fetch());
    } on ApiException catch (e) {
      showSnackBar(title: 'Could not load products', message: e.message, type: ToastificationType.error);
    } finally {
      isLoading(false); // always reset, even on error (ISS-28)
    }
  }
}
```

`products.clear()` at the start is no longer needed. `assignAll` swaps the list in one go, so cached products don't flash empty first.

### 9.5 `lib/modules/home/controllers/product_category_controllers.dart`

```dart
class CategoryController extends GetxController {
  final ProductRepository _repo = Get.find<ProductRepository>();

  final isLoading = false.obs;
  final RxString selectedCategoryName = 'All'.obs;
  final RxList<ProductCategory> productCategories = <ProductCategory>[].obs;

  Future<void> getCategories({bool forceRefresh = false}) async {
    isLoading(true);
    try {
      final list = await _repo.productCategories(forceRefresh: forceRefresh);
      productCategories.assignAll([
        ProductCategory(name: 'All', slug: 'all', url: 'all'),
        ...list,
      ]);
    } on ApiException catch (e) {
      showSnackBar(title: 'Could not load categories', message: e.message, type: ToastificationType.error);
    } finally {
      isLoading(false);
    }
  }
}
```

Remove `import 'dart:convert';` (no more `jsonEncode`).

### 9.6 `lib/modules/home/home_screen.dart` — pull-to-refresh

Pull-to-refresh should **skip the cache** and **wait** until loading finishes, so the spinner stays until the data is in (ISS-24):

```dart
Future<void> refreshEverything() => Future.wait([
      _categoryController.getCategories(forceRefresh: true),
      _productListController.getAllProducts(forceRefresh: true),
    ]);

// in RefreshIndicator:
onRefresh: refreshEverything,
```

**Checkpoint:** `flutter analyze`. There should be no errors in `lib/`. Run the app and sign in.

---

## 10. `lib/utils/helpers/helper_function.dart` — `logout()`

```dart
Future<void> logout() async {
  await Get.find<LocalStorageHelper>().clearAll();   // tokens + profile, now awaited
  if (Get.isRegistered<CartController>()) {
    Get.find<CartController>().clear();               // cart belongs to this user
  }
  Get.offAllNamed(Routes.signin);                     // named route → binding runs (ISS-06)
}
```

- Return type `Future<void>` (it was `void`), because `ApiClient` needs `Future<void> Function()` for `onSessionExpired`.
- **Product cache is kept.** It is public data and makes the next sign-in faster.
- Replace `import '.../signin_screen.dart'` with `import 'package:e_commerce_2/routes/app_routes.dart'`, and add the `cart_controller.dart` import. The helper no longer depends on a screen.

---

## 11. Cart stored in shared_preferences

### 11.1 `lib/modules/cart/models/cart_item.dart` — NEW

Store only what the cart needs, not the whole `Products` object with its reviews.

```dart
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';

class CartItem {
  CartItem({
    required this.productId,
    required this.title,
    required this.price,
    this.thumbnail,
    this.quantity = 1,
  });

  final int productId;
  final String title;
  final double price;
  final String? thumbnail;
  int quantity;

  double get total => price * quantity;

  factory CartItem.fromProduct(Products p) => CartItem(
        productId: p.id!.toInt(),
        title: p.title ?? '',
        price: (p.price ?? 0).toDouble(),
        thumbnail: p.thumbnail,
      );

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as int,
        title: json['title'] as String,
        price: (json['price'] as num).toDouble(),
        thumbnail: json['thumbnail'] as String?,
        quantity: json['quantity'] as int,
      );

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'title': title,
        'price': price,
        'thumbnail': thumbnail,
        'quantity': quantity,
      };
}
```

### 11.2 `lib/modules/cart/controllers/cart_controller.dart` — NEW

The cart loads once when the app starts and **saves itself on every change** (`ever` watches the list). You never have to remember to call save.

```dart
import 'package:get/get.dart';

import 'package:e_commerce_2/modules/cart/models/cart_item.dart';
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/utils/helpers/preferences_helper.dart';

class CartController extends GetxController {
  final PreferencesHelper _prefs = Get.find<PreferencesHelper>();
  final RxList<CartItem> items = <CartItem>[].obs;

  int get count => items.fold(0, (sum, i) => sum + i.quantity);
  double get total => items.fold(0.0, (sum, i) => sum + i.total);

  @override
  void onInit() {
    super.onInit();
    items.assignAll(_prefs.readCart().map(CartItem.fromJson)); // restore
    ever<List<CartItem>>(items, (_) => _save());                // auto-save
  }

  void add(Products product) {
    final i = items.indexWhere((c) => c.productId == product.id);
    if (i == -1) {
      items.add(CartItem.fromProduct(product));
    } else {
      items[i].quantity++;
      items.refresh(); // tell Obx and `ever` that an item inside changed
    }
  }

  void decrease(int productId) {
    final i = items.indexWhere((c) => c.productId == productId);
    if (i == -1) return;
    if (items[i].quantity > 1) {
      items[i].quantity--;
      items.refresh();
    } else {
      items.removeAt(i);
    }
  }

  void remove(int productId) => items.removeWhere((c) => c.productId == productId);
  void clear() => items.clear();

  Future<void> _save() => _prefs.saveCart(items.map((c) => c.toJson()).toList());
}
```

It is registered in `main.dart` (step 8.1). Leave its `Get.put` out until this step if you want earlier checkpoints to compile.

### 11.3 Using it in screens (examples)

```dart
final cart = Get.find<CartController>();

// "Add to cart" on a product card / details screen
IconButton(
  icon: const Icon(Icons.add_shopping_cart),
  onPressed: () => cart.add(product),
);

// Badge on the bottom bar or app bar
Obx(() => Text('${cart.count}'));

// cart_screen.dart body
Obx(() => ListView(
  children: [
    for (final item in cart.items)
      ListTile(
        leading: item.thumbnail == null ? null : Image.network(item.thumbnail!, width: 48),
        title: Text(item.title),
        subtitle: Text('\$${item.price.toStringAsFixed(2)} × ${item.quantity}'),
        trailing: IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: () => cart.decrease(item.productId),
        ),
      ),
  ],
));
```

**Checkpoint:** `flutter analyze`, then a full rebuild (stop and `flutter run`). New plugins and `main()` changes are not picked up by hot reload.

---

## 12. Optional: keep the user signed in (splash)

Now that tokens and the profile are stored safely and the token refreshes itself, the splash screen can skip sign-in when a session exists (ISS-18). In `lib/modules/splash/splash_screen_controller.dart`:

```dart
void _checkAuth() async {
  await Future.delayed(const Duration(seconds: 2));
  final token = await Get.find<LocalStorageHelper>().getAccessToken();
  if (token == null || token.isEmpty) {
    Get.offAllNamed(Routes.signin);
    return;
  }
  await Get.find<UserController>().getUserProfile(useLocal: true); // instant, from secure storage
  Get.offAllNamed(Routes.home);
}
```

If the saved token has expired, the first API call on home gets a 401. The interceptor then refreshes it without the user noticing.

---

## 13. Final clean-up

Run these searches; each should return **nothing**:

| Search in `lib/` | Means |
|---|---|
| `get_connect` | GetConnect fully removed |
| `GetStorage` | get_storage fully removed |
| `ApiClient(appbaseurl` | No stray clients left |
| `.body` (on API responses) | All controllers use models |
| `setAccessToken` | All callers use `setTokens` |
| `LocalStorageHelper()` (with brackets) | Only `main.dart` should create one |

Then: `flutter pub get` → `flutter analyze` → full restart.

---

## 14. Test checklist

| # | Do this | Expected |
|---|---|---|
| 1 | Sign in with `emilys` / `emilyspass` | Home opens, greeting shows "Emily". |
| 2 | Sign in with a wrong password | Toast says **"Invalid credentials"** (the server's own text, not "Invalid Authentication. Kindly login again"). |
| 3 | Debug console during sign-in | Shows `POST https://dummyjson.com/auth/login` and status 200. **No password, no token** printed. |
| 4 | Open home, close the app, turn on **airplane mode**, open again | Products and categories still appear (from cache). |
| 5 | Airplane mode, pull to refresh | Toast "No internet connection…"; the list stays. |
| 6 | Add 2 products to the cart, force-close, reopen | Cart still has both, with the right quantities. |
| 7 | Log out, sign in again | Cart is empty; products load instantly (cache kept). |
| 8 | Tap a category pill | Correct URL `/products/category/<slug>` (ISS-13 fixed). |
| 9 | Token refresh: temporarily set `'expiresInMins': 1` in the login request, wait 2 minutes, pull to refresh | Console shows a 401, then `POST /auth/refresh`, then the request succeeds; you stay signed in. |
| 10 | Debug only: look at shared_preferences contents (Android Studio → Device Explorer → `data/data/com.example.e_commerce_2/shared_prefs/`) | Only `cart_items`, `cache_products`, `cache_categories`, with **no token and no profile**. |

---

## 15. Problems you may hit

| Symptom | Cause | Fix |
|---|---|---|
| `"ProductRepository" not found. You need to call Get.put…` | A controller was created before its repository was registered. | Check the order in `main.dart` (storage → client → repositories → controllers). |
| URL like `https://dummyjson.comproducts/...` | A path without a leading `/`. | Step 4. |
| `MissingPluginException` | Hot reload after adding or changing plugins. | Stop the app and run it again. |
| `InvalidKeyException: Failed to unwrap key` after reinstall | Android restored a backup of secure storage. | Step 3.2 (`allowBackup="false"`), then uninstall and reinstall once. |
| Cart value always null | Key missing from `_allKeys` in `PreferencesHelper`. | Every key must be in the allow-list. |
| Toast shows `Instance of 'ApiException'` | `ApiException.toString()` missing. | Keep the `toString` override (6.1), or show `e.message`. |
| Endless 401 → refresh → 401 | The refresh call is going through the intercepted Dio. | Refresh must use `_plainDio` (6.2). |

---

## 16. Issues this closes

| Issue | How |
|---|---|
| ISS-04 | Server message shown via `ApiException.fromDio`. |
| ISS-05 | A 500 no longer logs out; only a failed token refresh does. |
| ISS-06 | `logout()` awaits clearing, uses the named route, doesn't import a screen. |
| ISS-07, ISS-08 | Profile save awaited and assigned to `currentUser`. |
| ISS-09 | One `ApiClient`, one of each repository, constructor injection. |
| ISS-13 | Leading `/` on `productsByCategory`. |
| ISS-18 | (Optional step 12) splash respects a saved session. |
| ISS-24 | Pull-to-refresh awaits `Future.wait`. |
| ISS-25 | Dio throws on any non-2xx status. |
| ISS-27 | Upload gets a token and a correct multipart header. |
| ISS-28 | `isLoading` reset in `finally`. |
| ISS-29 | Network log is debug-only, with no bodies or headers; storage prints removed. |

New: a persistent cart, an offline product cache, and automatic token refresh.
