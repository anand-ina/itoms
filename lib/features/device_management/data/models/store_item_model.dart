class StoreItemModel {
  final String id;
  final String name;
  final String merchantId;
  final String merchantName;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String area;
  final String pinCode;
  final String state;
  final String locality;
  final String status;
  final int heartBeatTimeInterval;
  final int maxDeviceCount;
  final int currentDeviceCount;
  final int createdTs;
  final int updatedTs;

  StoreItemModel({
    required this.id,
    required this.name,
    required this.merchantId,
    required this.merchantName,
    this.contactName = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.area = '',
    this.pinCode = '',
    this.state = '',
    this.locality = '',
    this.status = 'ACTIVE',
    this.heartBeatTimeInterval = 1,
    this.maxDeviceCount = 0,
    this.currentDeviceCount = 0,
    this.createdTs = 0,
    this.updatedTs = 0,
  });

  factory StoreItemModel.fromJson(Map<String, dynamic> json) {
    return StoreItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      merchantId: json['merchantId'] as String? ?? '',
      merchantName: json['merchantName'] as String? ?? '',
      contactName: json['contactName'] as String? ?? '',
      contactEmail: json['contactEmail'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      area: json['area'] as String? ?? '',
      pinCode: json['pinCode'] as String? ?? '',
      state: json['state'] as String? ?? '',
      locality: json['locality'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      heartBeatTimeInterval: (json['heartBeatTimeInterval'] as num?)?.toInt() ?? 1,
      maxDeviceCount: (json['maxDeviceCount'] as num?)?.toInt() ?? 0,
      currentDeviceCount: (json['currentDeviceCount'] as num?)?.toInt() ?? 0,
      createdTs: (json['createdTs'] as num?)?.toInt() ?? 0,
      updatedTs: (json['updatedTs'] as num?)?.toInt() ?? 0,
    );
  }
}
