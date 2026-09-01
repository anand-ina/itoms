class DeviceConnectionItemModel {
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

  DeviceConnectionItemModel({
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
  });

  factory DeviceConnectionItemModel.fromJson(Map<String, dynamic> json) {
    final rawAcquirers = json['acquirerIds'];
    final List<String> acqList = [];
    if (rawAcquirers is List) {
      for (final item in rawAcquirers) {
        if (item != null) acqList.add(item.toString());
      }
    }

    return DeviceConnectionItemModel(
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
    );
  }
}
