import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/repositories/i_reviews_repository.dart';
import '../models/max_device_count_request_model.dart';

class ReviewsRepository implements IReviewsRepository {
  final ApiClient _apiClient;

  ReviewsRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> get _contextPayload => {
        'apiInContext': {
          'inputRefId': 'REF-${DateTime.now().millisecondsSinceEpoch}',
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
      };

  @override
  Future<MaxDeviceCountRequestResponseModel> fetchAllRequests() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.fetchAllMaxDeviceCountRequestsUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return MaxDeviceCountRequestResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return MaxDeviceCountRequestResponseModel(
        code: '500',
        message: 'Failed to fetch max device count requests',
        requests: [],
      );
    } catch (e) {
      if (e is AppException) {
        return MaxDeviceCountRequestResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          requests: [],
        );
      }
      return MaxDeviceCountRequestResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        requests: [],
      );
    }
  }
}
