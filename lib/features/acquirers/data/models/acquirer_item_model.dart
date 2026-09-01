class AcquirerItemModel {
  final String id;
  final String ppName;
  final String ppBaseUrl;
  final dynamic ppId;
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

  AcquirerItemModel({
    required this.id,
    required this.ppName,
    required this.ppBaseUrl,
    required this.ppId,
    required this.ppMwRequesterId,
    required this.serviceDataProtocol,
    required this.serviceAuthType,
    required this.serviceAuthEnabled,
    required this.connectivityType,
    required this.pinTransRequired,
    required this.dataEncRequired,
    required this.macCheckRequired,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.pinCode,
    required this.status,
    required this.enteredBy,
    required this.enteredDate,
    required this.updatedBy,
    required this.updatedDate,
  });

  factory AcquirerItemModel.fromJson(Map<String, dynamic> json) {
    return AcquirerItemModel(
      id: json['id'] as String? ?? '',
      ppName: json['ppName'] as String? ?? '',
      ppBaseUrl: json['ppBaseUrl'] as String? ?? '',
      ppId: json['ppId'] ?? '',
      ppMwRequesterId: json['ppMwRequesterId'] as String? ?? '',
      serviceDataProtocol: json['serviceDataProtocol'] as String? ?? 'JSON',
      serviceAuthType: json['serviceAuthType'] as String? ?? 'JWT',
      serviceAuthEnabled: json['serviceAuthEnabled'] as bool? ?? true,
      connectivityType: json['connectivityType'] as String? ?? 'MTLS',
      pinTransRequired: (json['pinTransRequired'] as num?)?.toInt() ?? 3,
      dataEncRequired: (json['dataEncRequired'] as num?)?.toInt() ?? 3,
      macCheckRequired: (json['macCheckRequired'] as num?)?.toInt() ?? 0,
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      country: json['country'] as String? ?? '',
      pinCode: json['pinCode'] as String? ?? '',
      status: json['status'] as String? ?? 'A',
      enteredBy: json['enteredBy'] as String? ?? '',
      enteredDate: (json['enteredDate'] as num?)?.toInt() ?? 0,
      updatedBy: json['updatedBy'] as String? ?? '',
      updatedDate: (json['updatedDate'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ppName': ppName,
      'ppBaseUrl': ppBaseUrl,
      'ppId': ppId,
      'ppMwRequesterId': ppMwRequesterId,
      'serviceDataProtocol': serviceDataProtocol,
      'serviceAuthType': serviceAuthType,
      'serviceAuthEnabled': serviceAuthEnabled,
      'connectivityType': connectivityType,
      'pinTransRequired': pinTransRequired,
      'dataEncRequired': dataEncRequired,
      'macCheckRequired': macCheckRequired,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'pinCode': pinCode,
      'status': status,
      'enteredBy': enteredBy,
      'enteredDate': enteredDate,
      'updatedBy': updatedBy,
      'updatedDate': updatedDate,
    };
  }

  String get formattedEnteredDate {
    if (enteredDate == 0) return '-';
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(enteredDate);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final second = dt.second.toString().padLeft(2, '0');
      return '$day/$month/$year, $hour:$minute:$second';
    } catch (_) {
      return enteredDate.toString();
    }
  }
}
