import '../../data/models/client_roles_response_model.dart';
import '../../data/models/user_list_response_model.dart';

abstract class IUserManagementRepository {
  Future<UserListResponseModel> fetchAllUserDetails({
    required int first,
    required int max,
    String name = '',
  });

  Future<void> createUser({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String userType,
  });

  Future<ClientRolesResponseModel> fetchClientRoles();

  Future<ClientRolesResponseModel> fetchUserRoles(String userId);

  Future<void> unassignClientRoles({
    required String userId,
    required List<Map<String, dynamic>> clientRoleData,
  });

  Future<void> assignClientRoles({
    required String userId,
    required List<Map<String, dynamic>> assignRoleData,
  });
}
