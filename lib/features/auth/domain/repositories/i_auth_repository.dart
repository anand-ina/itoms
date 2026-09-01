import '../../data/models/login_response_model.dart';

abstract class IAuthRepository {
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  });

  Future<void> saveLoginData(LoginResponseModel response, String username);

  Future<bool> isLoggedIn();

  Future<void> logout();

  Future<Map<String, dynamic>> updatePassword({
    required String oldPassword,
    required String newPassword,
  });
}
