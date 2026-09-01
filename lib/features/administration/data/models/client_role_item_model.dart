class ClientRoleItemModel {
  final String id;
  final String name;
  final String description;
  final bool composite;
  final bool clientRole;
  final String containerId;

  const ClientRoleItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.composite,
    required this.clientRole,
    required this.containerId,
  });

  factory ClientRoleItemModel.fromJson(Map<String, dynamic> json) {
    return ClientRoleItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      composite: json['composite'] as bool? ?? false,
      clientRole: json['clientRole'] as bool? ?? false,
      containerId: json['containerId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'composite': composite,
      'clientRole': clientRole,
      'containerId': containerId,
    };
  }
}
