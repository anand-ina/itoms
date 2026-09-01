class MaxDeviceCountRequestModel {
  final String id;
  final String createdBy;
  final String updatedBy;
  final bool isDeleted;
  final int createdTs;
  final int updatedTs;
  final String moduleId;
  final String moduleType;
  final String moduleName;
  final int currentDeviceMaxCount;
  final int requestedDeviceMaxCount;
  final String maxDeviceCountRequestStatus;

  MaxDeviceCountRequestModel({
    required this.id,
    required this.createdBy,
    required this.updatedBy,
    required this.isDeleted,
    required this.createdTs,
    required this.updatedTs,
    required this.moduleId,
    required this.moduleType,
    required this.moduleName,
    required this.currentDeviceMaxCount,
    required this.requestedDeviceMaxCount,
    required this.maxDeviceCountRequestStatus,
  });

  factory MaxDeviceCountRequestModel.fromJson(Map<String, dynamic> json) {
    int parseTs(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    int parseIntVal(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return MaxDeviceCountRequestModel(
      id: json['id']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      updatedBy: json['updatedBy']?.toString() ?? '',
      isDeleted: json['isDeleted'] as bool? ?? false,
      createdTs: parseTs(json['createdTs']),
      updatedTs: parseTs(json['updatedTs']),
      moduleId: json['moduleId']?.toString() ?? '',
      moduleType: json['moduleType']?.toString() ?? 'MERCHANT',
      moduleName: json['moduleName']?.toString() ?? '',
      currentDeviceMaxCount: parseIntVal(json['currentDeviceMaxCount']),
      requestedDeviceMaxCount: parseIntVal(json['requestedDeviceMaxCount']),
      maxDeviceCountRequestStatus: json['maxDeviceCountRequestStatus']?.toString() ?? 'PENDING',
    );
  }

  String get truncatedId {
    if (id.length <= 16) return id;
    final start = id.substring(0, 8);
    final end = id.substring(id.length - 5);
    return '$start...$end';
  }

  String get formattedCreatedDate {
    if (createdTs <= 0) return '-';
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(createdTs);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final second = dt.second.toString().padLeft(2, '0');
      return '$day/$month/$year, $hour:$minute:$second';
    } catch (_) {
      return '-';
    }
  }
}

class MaxDeviceCountRequestResponseModel {
  final String code;
  final String message;
  final List<MaxDeviceCountRequestModel> requests;

  MaxDeviceCountRequestResponseModel({
    required this.code,
    required this.message,
    required this.requests,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory MaxDeviceCountRequestResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['requests'] ?? json['items'];
    final List<MaxDeviceCountRequestModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(MaxDeviceCountRequestModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(MaxDeviceCountRequestModel.fromJson(rawList));
    }

    return MaxDeviceCountRequestResponseModel(
      code: code,
      message: message,
      requests: list,
    );
  }
}
