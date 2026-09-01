class DeviceAuditItemModel {
  final String auditMessage;
  final String timestamp;

  DeviceAuditItemModel({
    this.auditMessage = '',
    this.timestamp = '',
  });

  factory DeviceAuditItemModel.fromJson(Map<String, dynamic> json) {
    return DeviceAuditItemModel(
      auditMessage: json['auditMessage']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }

  static List<DeviceAuditItemModel> fromJsonList(dynamic json) {
    if (json is List) {
      return json
          .map((item) => DeviceAuditItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
