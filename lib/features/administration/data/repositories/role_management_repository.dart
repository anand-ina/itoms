import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/repositories/i_role_management_repository.dart';
import '../models/client_roles_response_model.dart';

class RoleManagementRepository implements IRoleManagementRepository {
  final ApiClient apiClient;

  RoleManagementRepository({required this.apiClient});

  @override
  Future<ClientRolesResponseModel> fetchRoles({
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
      ApiConstants.fetchClientRolesUrl,
      data: payload,
    );

    return ClientRolesResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> createRole({
    required String name,
    required String description,
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "web-client"
      },
      "clientRoleData": [
        {
          "id": "string",
          "name": name,
          "description": description,
        }
      ],
      "userId": "d28dda36-36da-439f-aa2b-94f104cbe492",
    };

    await apiClient.post(
      ApiConstants.createClientRoleUrl,
      data: payload,
    );
  }
}
