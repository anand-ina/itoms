class DeviceSearchReportModel {
  final String id;
  final String serialNumber;
  final String modelName;
  final String modelId;
  final String status;
  final String merchantName;
  final String merchantId;
  final String storeId;
  final String storeName;
  final List<String> acquirerIds;
  final String terminalId;
  final String? onlineStatus;
  final String? lastConnectedTime;
  final String? osVersion;
  final String? batteryStatus;

  DeviceSearchReportModel({
    required this.id,
    required this.serialNumber,
    required this.modelName,
    required this.modelId,
    required this.status,
    required this.merchantName,
    required this.merchantId,
    required this.storeId,
    required this.storeName,
    required this.acquirerIds,
    required this.terminalId,
    this.onlineStatus,
    this.lastConnectedTime,
    this.osVersion,
    this.batteryStatus,
  });

  factory DeviceSearchReportModel.fromJson(Map<String, dynamic> json) {
    final rawAcquirers = json['acquirerIds'];
    final List<String> acqList = [];
    if (rawAcquirers is List) {
      for (final item in rawAcquirers) {
        if (item != null) acqList.add(item.toString());
      }
    }

    return DeviceSearchReportModel(
      id: json['id']?.toString() ?? '',
      serialNumber: json['serialNumber']?.toString() ?? '',
      modelName: json['modelName']?.toString() ?? '',
      modelId: json['modelId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      merchantName: json['merchantName']?.toString() ?? '',
      merchantId: json['merchantId']?.toString() ?? '',
      storeId: json['storeId']?.toString() ?? '',
      storeName: json['storeName']?.toString() ?? '',
      acquirerIds: acqList,
      terminalId: json['terminalId']?.toString() ?? '',
      onlineStatus: json['onlineStatus']?.toString(),
      lastConnectedTime: json['lastConnectedTime']?.toString(),
      osVersion: json['osVersion']?.toString(),
      batteryStatus: json['batteryStatus']?.toString(),
    );
  }
}

class DeviceSearchReportResponseModel {
  final String code;
  final String message;
  final List<DeviceSearchReportModel> reports;

  DeviceSearchReportResponseModel({
    required this.code,
    required this.message,
    required this.reports,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory DeviceSearchReportResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['reports'];
    final List<DeviceSearchReportModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceSearchReportModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(DeviceSearchReportModel.fromJson(rawList));
    }

    return DeviceSearchReportResponseModel(
      code: code,
      message: message,
      reports: list,
    );
  }
}
