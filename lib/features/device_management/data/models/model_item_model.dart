class ModelItemModel {
  final String id;
  final String name;
  final String description;
  final String oem;
  final String modelLogoUrl;
  final int createdTs;
  final int updatedTs;
  final String createdBy;
  final String updatedBy;
  final bool isDeleted;

  ModelItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.oem,
    this.modelLogoUrl = '',
    this.createdTs = 0,
    this.updatedTs = 0,
    this.createdBy = '',
    this.updatedBy = '',
    this.isDeleted = false,
  });

  factory ModelItemModel.fromJson(Map<String, dynamic> json) {
    return ModelItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      oem: json['oem'] as String? ?? '',
      modelLogoUrl: json['modelLogoUrl'] as String? ?? '',
      createdTs: (json['createdTs'] as num?)?.toInt() ?? 0,
      updatedTs: (json['updatedTs'] as num?)?.toInt() ?? 0,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String? ?? '',
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }

  String get formattedCreatedDate {
    if (createdTs == 0) return '-';
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(createdTs);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final second = dt.second.toString().padLeft(2, '0');
      return '$day/$month/$year\n$hour:$minute:$second';
    } catch (_) {
      return createdTs.toString();
    }
  }
}
