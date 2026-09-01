class DeviceAuditReportItemModel {
  final String auditMessage;
  final String timestamp;

  DeviceAuditReportItemModel({
    required this.auditMessage,
    required this.timestamp,
  });

  factory DeviceAuditReportItemModel.fromJson(Map<String, dynamic> json) {
    return DeviceAuditReportItemModel(
      auditMessage: (json['auditMessage']?.toString() ?? '').trim(),
      timestamp: (json['timestamp']?.toString() ?? '').trim(),
    );
  }
}

class DeviceAuditReportResponseModel {
  final String code;
  final String message;
  final List<DeviceAuditReportItemModel> logs;

  DeviceAuditReportResponseModel({
    required this.code,
    required this.message,
    required this.logs,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory DeviceAuditReportResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['logs'] ?? json['reports'];
    final List<DeviceAuditReportItemModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceAuditReportItemModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(DeviceAuditReportItemModel.fromJson(rawList));
    }

    return DeviceAuditReportResponseModel(
      code: code,
      message: message,
      logs: list,
    );
  }
}
