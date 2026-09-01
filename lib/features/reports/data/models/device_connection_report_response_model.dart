import 'device_connection_item_model.dart';

class DeviceConnectionReportResponseModel {
  final String code;
  final String message;
  final List<DeviceConnectionItemModel> reports;

  DeviceConnectionReportResponseModel({
    required this.code,
    required this.message,
    required this.reports,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory DeviceConnectionReportResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['reports'];
    final List<DeviceConnectionItemModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceConnectionItemModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(DeviceConnectionItemModel.fromJson(rawList));
    }

    return DeviceConnectionReportResponseModel(
      code: code,
      message: message,
      reports: list,
    );
  }
}
