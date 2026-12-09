import 'package:e_commerce_2/utils/end_points.dart';
import '../../modules/home/models/product_category.dart';
import '../../modules/home/models/product_list_response.dart';
import '../../utils/helpers/shared_preferences_helper.dart';
import '../api/api_client.dart';
import '../api/api_exceptions.dart';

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