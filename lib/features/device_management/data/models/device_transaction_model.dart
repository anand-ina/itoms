class DeviceTransactionItemModel {
  final String mid;
  final String tid;
  final String stanNo;
  final String batchNo;
  final String deviceId;
  final String transType;
  final String posEntryMode;
  final String posConditionCode;
  final double txnAmount;
  final double txnOtherAmount;
  final int txnDate;
  final String accLast4;
  final String ppTxnRrn;
  final String ppResponseCode;
  final String ppResponseMsg;
  final String ppAuthCode;
  final String reverseStatus;
  final String transactionStatus;
  final String invoiceNumber;
  final String msgType;

  const DeviceTransactionItemModel({
    this.mid = '',
    this.tid = '',
    this.stanNo = '',
    this.batchNo = '',
    this.deviceId = '',
    this.transType = '',
    this.posEntryMode = '',
    this.posConditionCode = '',
    this.txnAmount = 0.0,
    this.txnOtherAmount = 0.0,
    this.txnDate = 0,
    this.accLast4 = '',
    this.ppTxnRrn = '',
    this.ppResponseCode = '',
    this.ppResponseMsg = '',
    this.ppAuthCode = '',
    this.reverseStatus = 'N',
    this.transactionStatus = '',
    this.invoiceNumber = '',
    this.msgType = '',
  });

  factory DeviceTransactionItemModel.fromJson(Map<String, dynamic> json) {
    return DeviceTransactionItemModel(
      mid: json['mid']?.toString() ?? '',
      tid: json['tid']?.toString() ?? '',
      stanNo: json['stanNo']?.toString() ?? '',
      batchNo: json['batchNo']?.toString() ?? '',
      deviceId: json['deviceId']?.toString() ?? '',
      transType: json['transType']?.toString() ?? '',
      posEntryMode: json['posEntryMode']?.toString() ?? '',
      posConditionCode: json['posConditionCode']?.toString() ?? '',
      txnAmount: (json['txnAmount'] as num?)?.toDouble() ?? 0.0,
      txnOtherAmount: (json['txnOtherAmount'] as num?)?.toDouble() ?? 0.0,
      txnDate: (json['txnDate'] as num?)?.toInt() ?? 0,
      accLast4: json['accLast4']?.toString() ?? '',
      ppTxnRrn: json['ppTxnRrn']?.toString() ?? '',
      ppResponseCode: json['ppResponseCode']?.toString() ?? '',
      ppResponseMsg: json['ppResponseMsg']?.toString() ?? '',
      ppAuthCode: json['ppAuthCode']?.toString() ?? '',
      reverseStatus: json['reverseStatus']?.toString() ?? 'N',
      transactionStatus: json['transactionStatus']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
      msgType: json['msgType']?.toString() ?? '',
    );
  }

  String get maskedCard {
    final trimmed = accLast4.trim();
    if (trimmed.isEmpty) return '-';
    final last4 = trimmed.length > 4
        ? trimmed.substring(trimmed.length - 4)
        : trimmed;
    return '•••• $last4';
  }

  bool get isApproved {
    final status = transactionStatus.trim().toLowerCase();
    return status == 'approved' || status == 'success';
  }

  bool get isReversed => reverseStatus.trim().toUpperCase() == 'Y';

  String get formattedDate {
    if (txnDate <= 0) return '-';
    final dt = DateTime.fromMillisecondsSinceEpoch(txnDate);
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$min:$s';
  }
}

class DeviceTransactionSearchResponseModel {
  final List<DeviceTransactionItemModel> transactions;
  final int totalCount;

  const DeviceTransactionSearchResponseModel({
    required this.transactions,
    required this.totalCount,
  });

  factory DeviceTransactionSearchResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final outputData = json['outputData'] as Map<String, dynamic>? ?? {};
    final rawList = outputData['transactionDataList'];
    final List<DeviceTransactionItemModel> list = [];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(DeviceTransactionItemModel.fromJson(item));
        }
      }
    }
    return DeviceTransactionSearchResponseModel(
      transactions: list,
      totalCount: (outputData['totalCount'] as num?)?.toInt() ?? list.length,
    );
  }
}
