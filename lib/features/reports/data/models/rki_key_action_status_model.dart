class RkiKeyActionStatusModel {
  final String id;
  final String serialNumber;
  final String rkiActionType;
  final String status;
  final String rkiAcknowledgement;
  final String createdBy;
  final int createdTs;

  RkiKeyActionStatusModel({
    required this.id,
    required this.serialNumber,
    required this.rkiActionType,
    required this.status,
    required this.rkiAcknowledgement,
    required this.createdBy,
    required this.createdTs,
  });

  factory RkiKeyActionStatusModel.fromJson(Map<String, dynamic> json) {
    int parsedTs = 0;
    final rawTs = json['createdTs'];
    if (rawTs is int) {
      parsedTs = rawTs;
    } else if (rawTs is String) {
      parsedTs = int.tryParse(rawTs) ?? 0;
    }

    return RkiKeyActionStatusModel(
      id: json['id']?.toString() ?? '',
      serialNumber: json['serialNumber']?.toString() ?? '',
      rkiActionType: json['rkiActionType']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      rkiAcknowledgement: json['rkiAcknowledgement']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      createdTs: parsedTs,
    );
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

class RkiKeyActionStatusResponseModel {
  final String code;
  final String message;
  final List<RkiKeyActionStatusModel> items;

  RkiKeyActionStatusResponseModel({
    required this.code,
    required this.message,
    required this.items,
  });

  bool get isSuccess => code == '0000' || code == '200' || code == '0';

  factory RkiKeyActionStatusResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] is Map<String, dynamic>
        ? json['apiOutContext'] as Map<String, dynamic>
        : <String, dynamic>{};

    final code = apiOutContext['code']?.toString() ?? json['code']?.toString() ?? '';
    final message = apiOutContext['message']?.toString() ?? json['message']?.toString() ?? '';

    final rawList = json['outputData'] ?? json['data'] ?? json['items'] ?? json['reports'];
    final List<RkiKeyActionStatusModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(RkiKeyActionStatusModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(RkiKeyActionStatusModel.fromJson(rawList));
    }

    return RkiKeyActionStatusResponseModel(
      code: code,
      message: message,
      items: list,
    );
  }
}
