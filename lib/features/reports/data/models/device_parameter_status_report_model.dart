class DeviceParameterStatusReportModel {
  final String serialNumber;
  final String deviceId;
  final String merchantName;
  final String storeName;
  final String modelName;
  final String? jobStatus;
  final String? validFrom;
  final String? validUpTo;
  final String? errorMessage;

  DeviceParameterStatusReportModel({
    required this.serialNumber,
    required this.deviceId,
    required this.merchantName,
    required this.storeName,
    required this.modelName,
    this.jobStatus,
    this.validFrom,
    this.validUpTo,
    this.errorMessage,
  });

  factory DeviceParameterStatusReportModel.fromJson(Map<String, dynamic> json) {
    return DeviceParameterStatusReportModel(
      serialNumber: json['serialNumber']?.toString() ?? '',
      deviceId: json['deviceId']?.toString() ?? '',
      merchantName: json['merchantName']?.toString() ?? '',
      storeName: json['storeName']?.toString() ?? '',
      modelName: json['modelName']?.toString() ?? '',
      jobStatus: json['jobStatus']?.toString(),
      validFrom: json['validFrom']?.toString(),
      validUpTo: json['validUpTo']?.toString(),
      errorMessage: json['errorMessage']?.toString(),
    );
  }
}

class DeviceParameterStatusReportResponseModel {
  final String code;
  final String message;
  final List<DeviceParameterStatusReportModel> reports;

  DeviceParameterStatusReportResponseModel({
    required this.code,
    required this.message,
    required this.reports,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory DeviceParameterStatusReportResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['reports'];
    final List<DeviceParameterStatusReportModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceParameterStatusReportModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(DeviceParameterStatusReportModel.fromJson(rawList));
    }

    return DeviceParameterStatusReportResponseModel(
      code: code,
      message: message,
      reports: list,
    );
  }
}
