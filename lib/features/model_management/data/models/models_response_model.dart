import '../../../device_management/data/models/model_item_model.dart';

class ModelsResponseModel {
  final String code;
  final String message;
  final List<ModelItemModel> models;

  ModelsResponseModel({
    required this.code,
    required this.message,
    required this.models,
  });

  bool get isSuccess => code == '0000' || code == '200';

  factory ModelsResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    final rawList = json['outputData'];
    final List<ModelItemModel> list = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(ModelItemModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      list.add(ModelItemModel.fromJson(rawList));
    }

    return ModelsResponseModel(
      code: code,
      message: message,
      models: list,
    );
  }
}
