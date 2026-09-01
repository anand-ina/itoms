import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/repositories/i_acquirers_repository.dart';
import '../models/acquirers_response_model.dart';

class AcquirersRepository implements IAcquirersRepository {
  final ApiClient _apiClient;

  AcquirersRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> get _contextPayload => {
        'apiInContext': {
          'inputRefId': DateTime.now().millisecondsSinceEpoch.toString(),
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
      };

  @override
  Future<AcquirersResponseModel> fetchAllAcquirers() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllAcquirersUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return AcquirersResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch acquirers');
      }
    } catch (e) {
      throw Exception('Network or server error while fetching acquirers: $e');
    }
  }

  @override
  Future<bool> addAcquirer(Map<String, dynamic> acquirerInfo) async {
    try {
      final payload = {
        ..._contextPayload,
        'acquirerTnXInfo': acquirerInfo,
      };

      final response = await _apiClient.post(
        ApiConstants.addAcquirerUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final code = response.data['apiOutContext']?['code']?.toString();
        return code == '0000' || code == '200';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> updateAcquirer(String id, Map<String, dynamic> acquirerInfo) async {
    try {
      final payload = {
        ..._contextPayload,
        'gtmsCommonRequest': {'id': id},
        'acquirerTnXInfo': acquirerInfo,
      };

      final response = await _apiClient.post(
        ApiConstants.updateAcquirerUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final code = response.data['apiOutContext']?['code']?.toString();
        return code == '0000' || code == '200';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> deleteAcquirer(String id) async {
    try {
      final payload = {
        ..._contextPayload,
        'gtmsCommonRequest': {'id': id},
      };

      final response = await _apiClient.post(
        ApiConstants.deleteAcquirerUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final code = response.data['apiOutContext']?['code']?.toString();
        return code == '0000' || code == '200';
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
