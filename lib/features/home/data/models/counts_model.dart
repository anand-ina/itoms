class CountsModel {
  final int storeCount;
  final int merchantCount;
  final int terminalCount;
  final int modelCount;

  CountsModel({
    this.storeCount = 0,
    this.merchantCount = 0,
    this.terminalCount = 0,
    this.modelCount = 0,
  });

  factory CountsModel.fromJson(Map<String, dynamic> json) {
    int store = 0;
    int merchant = 0;
    int terminal = 0;
    int model = 0;

    if (json['outputData'] != null && json['outputData'] is List) {
      final list = json['outputData'] as List;
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          final name = item['name'] as String? ?? '';
          final count = (item['count'] as num?)?.toInt() ?? 0;
          if (name == 'StoreCount') store = count;
          if (name == 'MerchantCount') merchant = count;
          if (name == 'TerminalCount') terminal = count;
          if (name == 'ModelCount') model = count;
        }
      }
    }

    return CountsModel(
      storeCount: store,
      merchantCount: merchant,
      terminalCount: terminal,
      modelCount: model,
    );
  }
}
