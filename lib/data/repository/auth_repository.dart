import 'package:e_commerce_2/utils/end_points.dart';
import 'package:e_commerce_2/modules/auth/signin/models/signin_request.dart';
import '../../modules/auth/signin/models/signin_response.dart';
import '../api/api_client.dart';

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<SigninResponse> signIn(SigninRequest body) async {
    final json = await _api.post(ApiEndpoints.login, data: body.toJson(), auth: false);
    return SigninResponse.fromJson(json);
  }
}