import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/repositories/i_user_management_repository.dart';
import '../models/client_roles_response_model.dart';
import '../models/user_list_response_model.dart';

class UserManagementRepository implements IUserManagementRepository {
  final ApiClient apiClient;

  UserManagementRepository({required this.apiClient});

  @override
  Future<UserListResponseModel> fetchAllUserDetails({
    required int first,
    required int max,
    String name = '',
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "max": max.toString(),
      "first": first.toString(),
      "name": name,
    };

    final response = await apiClient.post(
      ApiConstants.fetchAllUserDetailsUrl,
      data: payload,
    );

    return UserListResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> createUser({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String userType,
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "username": username,
      "email": email,
      "firstName": firstName,
      "lastName": lastName,
      "otp": "False",
      "userType": userType,
      "portalURL": "https://terminal-management-system.netlify.app",
    };

    await apiClient.post(
      ApiConstants.createUserUrl,
      data: payload,
    );
  }

  @override
  Future<ClientRolesResponseModel> fetchClientRoles() async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "max": "200",
      "first": "0",
      "name": ""
    };

    final response = await apiClient.post(
      ApiConstants.fetchClientRolesUrl,
      data: payload,
    );

    return ClientRolesResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ClientRolesResponseModel> fetchUserRoles(String userId) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "userId": userId,
    };

    final response = await apiClient.post(
      ApiConstants.userRolesUrl,
      data: payload,
    );

    return ClientRolesResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> unassignClientRoles({
    required String userId,
    required List<Map<String, dynamic>> clientRoleData,
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "clientRoleData": clientRoleData,
      "userId": userId,
    };

    await apiClient.post(
      ApiConstants.unassignUrl,
      data: payload,
    );
  }

  @override
  Future<void> assignClientRoles({
    required String userId,
    required List<Map<String, dynamic>> assignRoleData,
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "assignRoleData": assignRoleData,
      "userId": userId,
    };

    await apiClient.post(
      ApiConstants.assignClientRoleToUserUrl,
      data: payload,
    );
  }
}
