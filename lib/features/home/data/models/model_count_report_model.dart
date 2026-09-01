class ModelCountItem {
  final String name;
  final int count;

  ModelCountItem({required this.name, required this.count});

  factory ModelCountItem.fromJson(Map<String, dynamic> json) {
    return ModelCountItem(
      name: json['name'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class ModelCountReportModel {
  final List<ModelCountItem> items;
  final int totalCount;

  ModelCountReportModel({required this.items, required this.totalCount});

  factory ModelCountReportModel.fromJson(Map<String, dynamic> json) {
    final list = <ModelCountItem>[];
    int total = 0;

    if (json['outputData'] != null && json['outputData'] is List) {
      for (final item in (json['outputData'] as List)) {
        if (item is Map<String, dynamic>) {
          final modelItem = ModelCountItem.fromJson(item);
          list.add(modelItem);
          total += modelItem.count;
        }
      }
    }

    return ModelCountReportModel(items: list, totalCount: total);
  }
}
