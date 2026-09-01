import 'acquirer_item_model.dart';

class AcquirersResponseModel {
  final String code;
  final String message;
  final List<AcquirerItemModel> acquirers;

  AcquirersResponseModel({
    required this.code,
    required this.message,
    required this.acquirers,
  });

  factory AcquirersResponseModel.fromJson(Map<String, dynamic> json) {
    final apiOutContext = json['apiOutContext'] as Map<String, dynamic>? ?? {};
    final code = apiOutContext['code'] as String? ?? '';
    final message = apiOutContext['message'] as String? ?? '';

    final rawList = json['outputData'];
    final List<AcquirerItemModel> acquirersList = [];

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          acquirersList.add(AcquirerItemModel.fromJson(item));
        }
      }
    } else if (rawList is Map<String, dynamic>) {
      acquirersList.add(AcquirerItemModel.fromJson(rawList));
    }

    return AcquirersResponseModel(
      code: code,
      message: message,
      acquirers: acquirersList,
    );
  }
}
