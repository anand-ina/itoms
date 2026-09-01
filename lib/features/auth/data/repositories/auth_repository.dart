import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../models/login_response_model.dart';

class AuthRepository implements IAuthRepository {
  final ApiClient apiClient;

  AuthRepository({required this.apiClient});

  @override
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "string",
      },
      "userMetaData": {
        "userId": username,
        "password": password,
      }
    };

    final response = await apiClient.post(
      ApiConstants.loginUrl,
      data: payload,
    );

    final loginResponse = LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
    await saveLoginData(loginResponse, username);
    return loginResponse;
  }

  @override
  Future<void> saveLoginData(LoginResponseModel response, String username) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (response.keyCloakTokenData?.accessToken != null) {
      await prefs.setString(AppConstants.keyAccessToken, response.keyCloakTokenData!.accessToken!);
    }
    if (response.keyCloakTokenData?.refreshToken != null) {
      await prefs.setString(AppConstants.keyRefreshToken, response.keyCloakTokenData!.refreshToken!);
    }
    if (response.keyCloakTokenData?.idToken != null) {
      await prefs.setString(AppConstants.keyIdToken, response.keyCloakTokenData!.idToken!);
    }
    if (response.sessionKeyId != null) {
      await prefs.setString(AppConstants.keySessionKeyId, response.sessionKeyId!);
    }
    if (response.clientRoles != null) {
      await prefs.setStringList(AppConstants.keyClientRoles, response.clientRoles!);
    }

    await prefs.setString(AppConstants.keyPreferredUsername, username);
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
  }

  @override
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(AppConstants.keyRefreshToken) ?? '';

    try {
      final payload = {
        "apiInContext": {
          "inputRefId": Helpers.generateRefId(),
          "timeStamp": Helpers.formatTimestamp(DateTime.now()),
        },
        "deviceMetaData": {
          "deviceId": "string",
        },
        "refreshToken": refreshToken,
      };

      await apiClient.post(
        ApiConstants.logoutUrl,
        data: payload,
      );
    } catch (_) {
      // Continue clearing local state even if server logout encounters network issue
    } finally {
      await prefs.clear();
    }
  }

  @override
  Future<Map<String, dynamic>> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(AppConstants.keyUserId) ?? 'd28dda36-36da-439f-aa2b-94f104cbe492';
    final userName = prefs.getString(AppConstants.keyPreferredUsername) ??
        prefs.getString(AppConstants.keyUserName) ??
        'tjs';

    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "string",
      },
      "userId": userId,
      "userName": userName,
      "oldPassword": oldPassword,
      "newPassword": newPassword,
    };

    final response = await apiClient.post(
      ApiConstants.updatePasswordUrl,
      data: payload,
    );

    return response.data as Map<String, dynamic>;
  }
}
