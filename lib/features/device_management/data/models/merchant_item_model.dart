class MerchantItemModel {
  final String id;
  final String name;
  final String createdBy;
  final String updatedBy;
  final int createdTs;
  final int updatedTs;
  final String contactName;
  final String email;
  final String phone;
  final String status;
  final String merchantGivenId;
  final int maxDeviceCount;
  final int currentDeviceCount;
  final int maxRkiCount;
  final int currentRkiCount;
  final bool isOtpRequired;
  final String? userId;

  MerchantItemModel({
    required this.id,
    required this.name,
    this.createdBy = '',
    this.updatedBy = '',
    this.createdTs = 0,
    this.updatedTs = 0,
    this.contactName = '',
    this.email = '',
    this.phone = '',
    this.status = 'ACTIVE',
    this.merchantGivenId = '',
    this.maxDeviceCount = 0,
    this.currentDeviceCount = 0,
    this.maxRkiCount = 0,
    this.currentRkiCount = 0,
    this.isOtpRequired = false,
    this.userId,
  });

  factory MerchantItemModel.fromJson(Map<String, dynamic> json) {
    final rawOtp = json['isOtpRequired'];
    final parsedOtp = rawOtp is bool
        ? rawOtp
        : rawOtp?.toString().trim().toLowerCase() == 'true';

    return MerchantItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String? ?? '',
      createdTs: (json['createdTs'] as num?)?.toInt() ?? 0,
      updatedTs: (json['updatedTs'] as num?)?.toInt() ?? 0,
      contactName: json['contactName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      merchantGivenId: json['merchantGivenId'] as String? ?? '',
      maxDeviceCount: (json['maxDeviceCount'] as num?)?.toInt() ?? 0,
      currentDeviceCount: (json['currentDeviceCount'] as num?)?.toInt() ?? 0,
      maxRkiCount: (json['maxRkiCount'] as num?)?.toInt() ?? 0,
      currentRkiCount: (json['currentRkiCount'] as num?)?.toInt() ?? 0,
      isOtpRequired: parsedOtp,
      userId: json['userId'] as String?,
    );
  }
}
