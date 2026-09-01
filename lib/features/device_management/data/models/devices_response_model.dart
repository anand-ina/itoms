import 'device_item_model.dart';

class DevicesResponseModel {
  final String code;
  final String message;
  final List<DeviceItemModel> devices;

  DevicesResponseModel({
    required this.code,
    required this.message,
    required this.devices,
  });

  bool get isSuccess => code == '0000' || code == '200';

  factory DevicesResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    final rawList = json['outputData'];
    final List<DeviceItemModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceItemModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(DeviceItemModel.fromJson(rawList));
    }

    return DevicesResponseModel(
      code: code,
      message: message,
      devices: list,
    );
  }
}
