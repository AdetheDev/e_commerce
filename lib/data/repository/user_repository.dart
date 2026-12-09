import 'package:e_commerce_2/utils/end_points.dart';

import '../../modules/auth/signin/models/profile_response.dart';
import '../api/api_client.dart';

class UserRepository {
  UserRepository(this._api);
  final ApiClient _api;

  Future<ProfileResponse> userProfile() async {
    final json = await _api.get(ApiEndpoints.profile);
    return ProfileResponse.fromJson(json);
  }
}