import '../../data/models/max_device_count_request_model.dart';

abstract class IReviewsRepository {
  Future<MaxDeviceCountRequestResponseModel> fetchAllRequests();
}
