import '../../../device_management/data/models/model_item_model.dart';

class ModelActionResponseModel {
  final String code;
  final String message;
  final ModelItemModel? modelData;

  ModelActionResponseModel({
    required this.code,
    required this.message,
    this.modelData,
  });

  bool get isSuccess => code == '0000' || code == '200';

  factory ModelActionResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    ModelItemModel? model;
    if (json['outputData'] is Map<String, dynamic>) {
      model = ModelItemModel.fromJson(json['outputData'] as Map<String, dynamic>);
    }

    return ModelActionResponseModel(
      code: code,
      message: message,
      modelData: model,
    );
  }
}
