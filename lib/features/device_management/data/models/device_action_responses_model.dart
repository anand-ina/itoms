import 'device_item_model.dart';

class DeleteDevicesResponseModel {
  final String code;
  final String message;
  final List<String> createdSerialNumbers;
  final List<dynamic> failed;

  DeleteDevicesResponseModel({
    required this.code,
    required this.message,
    required this.createdSerialNumbers,
    required this.failed,
  });

  bool get isSuccess => code == '0000' || code == '200';

  factory DeleteDevicesResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    final outputData = json['outputData'] as Map<String, dynamic>? ?? {};
    final rawCreated = outputData['created'];
    final List<String> serials = [];
    if (rawCreated is List) {
      for (final item in rawCreated) {
        if (item is Map<String, dynamic> && item['serialNumber'] != null) {
          serials.add(item['serialNumber'].toString());
        }
      }
    }

    final rawFailed = outputData['failed'];
    final List<dynamic> failedList = (rawFailed is List) ? rawFailed : [];

    return DeleteDevicesResponseModel(
      code: code,
      message: message,
      createdSerialNumbers: serials,
      failed: failedList,
    );
  }
}

class BulkBlockOrUnblockResponseModel {
  final String code;
  final String message;
  final List<DeviceItemModel> createdDevices;
  final List<dynamic> failed;

  BulkBlockOrUnblockResponseModel({
    required this.code,
    required this.message,
    required this.createdDevices,
    required this.failed,
  });

  bool get isSuccess => code == '0000' || code == '200';

  factory BulkBlockOrUnblockResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    final outputData = json['outputData'] as Map<String, dynamic>? ?? {};
    final rawCreated = outputData['created'];
    final List<DeviceItemModel> devices = [];
    if (rawCreated is List) {
      for (final item in rawCreated) {
        if (item is Map<String, dynamic>) {
          devices.add(DeviceItemModel.fromJson(item));
        }
      }
    }

    final rawFailed = outputData['failed'];
    final List<dynamic> failedList = (rawFailed is List) ? rawFailed : [];

    return BulkBlockOrUnblockResponseModel(
      code: code,
      message: message,
      createdDevices: devices,
      failed: failedList,
    );
  }
}

class DeviceSwapResponseModel {
  final String code;
  final String message;
  final DeviceItemModel? updatedDevice;

  DeviceSwapResponseModel({
    required this.code,
    required this.message,
    this.updatedDevice,
  });

  bool get isSuccess => code == '0000' || code == '200';

  factory DeviceSwapResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    final outputData = json['outputData'];
    DeviceItemModel? device;
    if (outputData is Map<String, dynamic>) {
      device = DeviceItemModel.fromJson(outputData);
    }

    return DeviceSwapResponseModel(
      code: code,
      message: message,
      updatedDevice: device,
    );
  }
}
