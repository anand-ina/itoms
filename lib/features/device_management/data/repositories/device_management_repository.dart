import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../acquirers/data/models/acquirer_item_model.dart';
import '../../domain/repositories/i_device_management_repository.dart';
import '../models/device_action_responses_model.dart';
import '../models/devices_response_model.dart';
import '../models/merchant_item_model.dart';
import '../models/model_item_model.dart';
import '../models/store_item_model.dart';

class DeviceManagementRepository implements IDeviceManagementRepository {
  final ApiClient _apiClient;

  DeviceManagementRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> get _contextPayload => {
        'apiInContext': {
          'inputRefId': DateTime.now().millisecondsSinceEpoch.toString(),
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
      };

  @override
  Future<DevicesResponseModel> fetchAllDevices() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllDevicesUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DevicesResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch devices');
      }
    } catch (e) {
      throw Exception('Network error while fetching devices: $e');
    }
  }

  @override
  Future<List<MerchantItemModel>> fetchAllMerchants() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllMerchantsUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        final List<MerchantItemModel> list = [];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              list.add(MerchantItemModel.fromJson(item));
            }
          }
        }
        return list;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<ModelItemModel>> fetchAllModels() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllModelsUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        final List<ModelItemModel> list = [];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              list.add(ModelItemModel.fromJson(item));
            }
          }
        }
        return list;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<AcquirerItemModel>> fetchAllAcquirers() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllAcquirersUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        final List<AcquirerItemModel> list = [];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              list.add(AcquirerItemModel.fromJson(item));
            }
          }
        }
        return list;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<StoreItemModel>> fetchMerchantAssociatedStores(String merchantId) async {
    try {
      final payload = {
        ..._contextPayload,
        'gtmsCommonRequest': {'id': merchantId},
      };

      final response = await _apiClient.post(
        ApiConstants.getAllMerchantAssociatedStoresUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        final List<StoreItemModel> list = [];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              list.add(StoreItemModel.fromJson(item));
            }
          }
        }
        return list;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<({bool success, String message})> _submitDeviceMutation(
    String url,
    Map<String, dynamic> payload, {
    required String defaultSuccessMessage,
    required String defaultErrorMessage,
  }) async {
    try {
      final response = await _apiClient.post(url, data: payload);

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final out = data['apiOutContext'] as Map<String, dynamic>? ?? {};
        final code = out['code']?.toString() ?? '';
        final message = out['message']?.toString() ?? '';
        final isOk = code == '0000' ||
            code == '200' ||
            out['status']?.toString().toUpperCase() == 'SUCCESS';
        return (
          success: isOk,
          message: message.isNotEmpty
              ? message
              : (isOk ? defaultSuccessMessage : defaultErrorMessage),
        );
      }
      return (success: false, message: defaultErrorMessage);
    } on AppException catch (e) {
      return (success: false, message: e.message);
    } catch (e) {
      return (
        success: false,
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Future<({bool success, String message})> addDevice(
    Map<String, dynamic> deviceInfo,
  ) {
    final payload = {
      ..._contextPayload,
      'deviceInfo': deviceInfo,
      'eventType': 'DEVICE',
      'eventSubType': 'CREATE',
    };

    return _submitDeviceMutation(
      ApiConstants.addDeviceUrl,
      payload,
      defaultSuccessMessage: 'Device is added Successfully',
      defaultErrorMessage: 'Failed to add device',
    );
  }

  @override
  Future<({bool success, String message})> updateDevice(
    String id,
    Map<String, dynamic> deviceInfo,
  ) {
    final payload = {
      ..._contextPayload,
      'gtmsCommonRequest': {'id': id},
      'deviceInfo': deviceInfo,
      'eventType': 'DEVICE',
      'eventSubType': 'UPDATE',
    };

    return _submitDeviceMutation(
      ApiConstants.updateDeviceUrl,
      payload,
      defaultSuccessMessage: 'Device details updated successfully',
      defaultErrorMessage: 'Failed to update device',
    );
  }

  @override
  Future<bool> deleteDevice(String id) async {
    try {
      final payload = {
        ..._contextPayload,
        'gtmsCommonRequest': {'id': id},
      };

      final response = await _apiClient.post(
        ApiConstants.deleteDeviceUrl,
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
  Future<DeleteDevicesResponseModel> deleteDevicesToReduceMaxCount(List<String> serialNumbers) async {
    try {
      final payload = {
        ..._contextPayload,
        'serialNumbersInfo': serialNumbers.map((sn) => {'serialNumber': sn}).toList(),
        'eventType': 'DEVICE',
        'eventSubType': 'DELETE',
      };

      final response = await _apiClient.post(
        ApiConstants.deleteDevicesToReduceMaxDeviceCountUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeleteDevicesResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeleteDevicesResponseModel(
        code: '500',
        message: 'Failed to delete devices',
        createdSerialNumbers: [],
        failed: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DeleteDevicesResponseModel(
          code: (e.statusCode ?? 400).toString(),
          message: e.message,
          createdSerialNumbers: [],
          failed: [],
        );
      }
      return DeleteDevicesResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        createdSerialNumbers: [],
        failed: [],
      );
    }
  }

  @override
  Future<BulkBlockOrUnblockResponseModel> bulkBlockOrUnblockDevices(
    List<String> serialNumbers,
    bool isBlock,
  ) async {
    try {
      final payload = {
        ..._contextPayload,
        'isBlock': isBlock.toString(),
        'serialNumbersInfo': serialNumbers.map((sn) => {'serialNumber': sn}).toList(),
      };

      final response = await _apiClient.post(
        ApiConstants.bulkBlockOrUnBlockUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return BulkBlockOrUnblockResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return BulkBlockOrUnblockResponseModel(
        code: '500',
        message: 'Failed to update device status',
        createdDevices: [],
        failed: [],
      );
    } catch (e) {
      if (e is AppException) {
        return BulkBlockOrUnblockResponseModel(
          code: (e.statusCode ?? 400).toString(),
          message: e.message,
          createdDevices: [],
          failed: [],
        );
      }
      return BulkBlockOrUnblockResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        createdDevices: [],
        failed: [],
      );
    }
  }

  @override
  Future<DeviceSwapResponseModel> swapDevice(
    String deviceId,
    String serialNumber,
    String terminalId,
  ) async {
    try {
      final payload = {
        ..._contextPayload,
        'gtmsCommonRequest': {'id': deviceId},
        'serialNumber': serialNumber,
        'terminalId': terminalId,
        'eventType': 'DEVICE',
        'eventSubType': 'SWAP',
      };

      final response = await _apiClient.post(
        ApiConstants.swapDeviceUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeviceSwapResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeviceSwapResponseModel(
        code: '500',
        message: 'Failed to swap device',
      );
    } catch (e) {
      if (e is AppException) {
        return DeviceSwapResponseModel(
          code: (e.statusCode ?? 400).toString(),
          message: e.message,
        );
      }
      return DeviceSwapResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}
