class DeviceSwapReportModel {
  final String currentDeviceSerialNumber;
  final String swappedOutDeviceSerialNumber;
  final String currentDeviceTerminalId;
  final String swappedOutDeviceTerminalId;
  final String deviceId;
  final String swappedOn;

  DeviceSwapReportModel({
    required this.currentDeviceSerialNumber,
    required this.swappedOutDeviceSerialNumber,
    required this.currentDeviceTerminalId,
    required this.swappedOutDeviceTerminalId,
    required this.deviceId,
    required this.swappedOn,
  });

  factory DeviceSwapReportModel.fromJson(Map<String, dynamic> json) {
    return DeviceSwapReportModel(
      currentDeviceSerialNumber: json['currentDeviceSerialNumber']?.toString() ?? '',
      swappedOutDeviceSerialNumber: json['swappedOutDeviceSerialNumber']?.toString() ?? '',
      currentDeviceTerminalId: json['currentDeviceTerminalId']?.toString() ?? '',
      swappedOutDeviceTerminalId: json['swappedOutDeviceTerminalId']?.toString() ?? '',
      deviceId: json['deviceId']?.toString() ?? '',
      swappedOn: json['swappedOn']?.toString() ?? '',
    );
  }

  String get formattedSwappedOnDate {
    if (swappedOn.isEmpty) return '-';
    try {
      final ts = int.tryParse(swappedOn);
      if (ts == null) return swappedOn;
      final dt = DateTime.fromMillisecondsSinceEpoch(ts);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final second = dt.second.toString().padLeft(2, '0');
      return '$day/$month/$year, $hour:$minute:$second';
    } catch (_) {
      return swappedOn;
    }
  }
}

class DeviceSwapReportResponseModel {
  final String code;
  final String message;
  final List<DeviceSwapReportModel> reports;

  DeviceSwapReportResponseModel({
    required this.code,
    required this.message,
    required this.reports,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory DeviceSwapReportResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['reports'];
    final List<DeviceSwapReportModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceSwapReportModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(DeviceSwapReportModel.fromJson(rawList));
    }

    return DeviceSwapReportResponseModel(
      code: code,
      message: message,
      reports: list,
    );
  }
}
