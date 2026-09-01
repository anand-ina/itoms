import '../../data/models/client_roles_response_model.dart';

abstract class IRoleManagementRepository {
  Future<ClientRolesResponseModel> fetchRoles({
    required int first,
    required int max,
    String name = '',
  });

  Future<void> createRole({
    required String name,
    required String description,
  });
}
