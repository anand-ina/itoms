class DeviceAssociatedAcquirerModel {
  final String id;
  final String ppName;
  final String ppBaseUrl;
  final int ppId;
  final String ppMwRequesterId;
  final String serviceDataProtocol;
  final String serviceAuthType;
  final bool serviceAuthEnabled;
  final String connectivityType;
  final int pinTransRequired;
  final int dataEncRequired;
  final int macCheckRequired;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pinCode;
  final String status;
  final String enteredBy;
  final int enteredDate;
  final String updatedBy;
  final int updatedDate;

  DeviceAssociatedAcquirerModel({
    this.id = '',
    this.ppName = '',
    this.ppBaseUrl = '',
    this.ppId = 0,
    this.ppMwRequesterId = '',
    this.serviceDataProtocol = '',
    this.serviceAuthType = '',
    this.serviceAuthEnabled = false,
    this.connectivityType = '',
    this.pinTransRequired = 0,
    this.dataEncRequired = 0,
    this.macCheckRequired = 0,
    this.address = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.pinCode = '',
    this.status = '',
    this.enteredBy = '',
    this.enteredDate = 0,
    this.updatedBy = '',
    this.updatedDate = 0,
  });

  factory DeviceAssociatedAcquirerModel.fromJson(Map<String, dynamic> json) {
    return DeviceAssociatedAcquirerModel(
      id: json['id']?.toString() ?? '',
      ppName: json['ppName']?.toString() ?? '',
      ppBaseUrl: json['ppBaseUrl']?.toString() ?? '',
      ppId: (json['ppId'] as num?)?.toInt() ?? 0,
      ppMwRequesterId: json['ppMwRequesterId']?.toString() ?? '',
      serviceDataProtocol: json['serviceDataProtocol']?.toString() ?? '',
      serviceAuthType: json['serviceAuthType']?.toString() ?? '',
      serviceAuthEnabled: json['serviceAuthEnabled'] as bool? ?? false,
      connectivityType: json['connectivityType']?.toString() ?? '',
      pinTransRequired: (json['pinTransRequired'] as num?)?.toInt() ?? 0,
      dataEncRequired: (json['dataEncRequired'] as num?)?.toInt() ?? 0,
      macCheckRequired: (json['macCheckRequired'] as num?)?.toInt() ?? 0,
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      pinCode: json['pinCode']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      enteredBy: json['enteredBy']?.toString() ?? '',
      enteredDate: (json['enteredDate'] as num?)?.toInt() ?? 0,
      updatedBy: json['updatedBy']?.toString() ?? '',
      updatedDate: (json['updatedDate'] as num?)?.toInt() ?? 0,
    );
  }

  static List<DeviceAssociatedAcquirerModel> fromJsonList(dynamic json) {
    if (json is List) {
      return json
          .map((item) => DeviceAssociatedAcquirerModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
