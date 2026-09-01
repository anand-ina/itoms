import 'client_role_item_model.dart';

class ClientRolesResponseModel {
  final List<ClientRoleItemModel> clientRolesList;
  final int totalNumberOfRolesCount;

  const ClientRolesResponseModel({
    required this.clientRolesList,
    required this.totalNumberOfRolesCount,
  });

  factory ClientRolesResponseModel.fromJson(Map<String, dynamic> json) {
    final list = json['clientRolesList'] as List<dynamic>? ?? [];
    final rolesList = list
        .map((e) => ClientRoleItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return ClientRolesResponseModel(
      clientRolesList: rolesList,
      totalNumberOfRolesCount: (json['totalNumberOfRolesCount'] as num?)?.toInt() ?? rolesList.length,
    );
  }
}
