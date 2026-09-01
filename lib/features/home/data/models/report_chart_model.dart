class ReportChartData {
  final Map<String, int> dateValues;

  ReportChartData({required this.dateValues});

  factory ReportChartData.fromJson(Map<String, dynamic> json) {
    final map = <String, int>{};
    if (json['outputData'] != null && json['outputData'] is Map<String, dynamic>) {
      final rawMap = json['outputData'] as Map<String, dynamic>;
      rawMap.forEach((key, value) {
        map[key] = (value as num?)?.toInt() ?? 0;
      });
    }
    return ReportChartData(dateValues: map);
  }
}
