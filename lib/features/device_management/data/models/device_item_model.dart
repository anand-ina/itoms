class DeviceItemModel {
  final String id;
  final String serialNumber;
  final String modelName;
  final String modelId;
  final String modelLogoUrl;
  final String storeId;
  final String storeName;
  final String terminalId;
  final String status;
  final String onlineStatus;
  final String merchantName;
  final String merchantId;
  final List<String> acquirerIds;
  final int createdTs;
  final int updatedTs;
  final bool isDeleted;

  DeviceItemModel({
    required this.id,
    required this.serialNumber,
    required this.modelName,
    required this.modelId,
    required this.modelLogoUrl,
    required this.storeId,
    required this.storeName,
    required this.terminalId,
    required this.status,
    this.onlineStatus = '',
    required this.merchantName,
    required this.merchantId,
    required this.acquirerIds,
    required this.createdTs,
    required this.updatedTs,
    required this.isDeleted,
  });

  factory DeviceItemModel.fromJson(Map<String, dynamic> json) {
    final rawAcquirers = json['acquirerIds'];
    final List<String> listAcquirers = [];
    if (rawAcquirers is List) {
      for (final item in rawAcquirers) {
        if (item != null) listAcquirers.add(item.toString());
      }
    }

    return DeviceItemModel(
      id: json['id'] as String? ?? '',
      serialNumber: json['serialNumber'] as String? ?? '',
      modelName: json['modelName'] as String? ?? '',
      modelId: json['modelId'] as String? ?? '',
      modelLogoUrl: json['modelLogoUrl'] as String? ?? '',
      storeId: json['storeId'] as String? ?? '',
      storeName: json['storeName'] as String? ?? '',
      terminalId: json['terminalId'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      onlineStatus: json['onlineStatus']?.toString() ?? '',
      merchantName: json['merchantName'] as String? ?? '',
      merchantId: json['merchantId'] as String? ?? '',
      acquirerIds: listAcquirers,
      createdTs: (json['createdTs'] as num?)?.toInt() ?? 0,
      updatedTs: (json['updatedTs'] as num?)?.toInt() ?? 0,
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serialNumber': serialNumber,
      'modelName': modelName,
      'modelId': modelId,
      'modelLogoUrl': modelLogoUrl,
      'storeId': storeId,
      'storeName': storeName,
      'terminalId': terminalId,
      'status': status,
      'onlineStatus': onlineStatus,
      'merchantName': merchantName,
      'merchantId': merchantId,
      'acquirerIds': acquirerIds,
      'createdTs': createdTs,
      'updatedTs': updatedTs,
      'isDeleted': isDeleted,
    };
  }

  String get formattedCreatedDate {
    if (createdTs == 0) return '-';
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(createdTs);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final second = dt.second.toString().padLeft(2, '0');
      return '$day/$month/$year\n$hour:$minute:$second';
    } catch (_) {
      return createdTs.toString();
    }
  }

  bool get isBlocked => status.toUpperCase() == 'BLOCK';
}
