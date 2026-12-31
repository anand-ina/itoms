import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/package_file_item_model.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../../device_management/data/models/merchant_item_model.dart';
import '../../../device_management/data/models/store_item_model.dart';
import '../../../home/data/models/model_count_report_model.dart';
import '../../domain/repositories/i_merchant_repository.dart';

class MerchantRepository implements IMerchantRepository {
  final ApiClient apiClient;

  MerchantRepository({required this.apiClient});

  Map<String, dynamic> _buildApiInContext() {
    return {
      'apiInContext': {
        'inputRefId': DateTime.now().millisecondsSinceEpoch.toString(),
        'timeStamp': DateTime.now().toUtc().toIso8601String(),
      },
    };
  }

  @override
  Future<List<MerchantItemModel>> fetchAllMerchants() async {
    try {
      final response = await apiClient.post(
        ApiConstants.getAllMerchantsUrl,
        data: _buildApiInContext(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => MerchantItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<StoreItemModel>> fetchAllStores() async {
    try {
      final response = await apiClient.post(
        ApiConstants.getAllStoresUrl,
        data: _buildApiInContext(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => StoreItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<MerchantItemModel?> fetchMerchantById(String merchantId) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': merchantId};

      final response = await apiClient.post(
        ApiConstants.getMerchantByIdUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['outputData'];
        if (data is Map<String, dynamic>) {
          return MerchantItemModel.fromJson(data);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<StoreItemModel>> fetchMerchantAssociatedStores(String merchantId) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': merchantId};

      final response = await apiClient.post(
        ApiConstants.getAllMerchantAssociatedStoresUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => StoreItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<ModelCountItem>> fetchMerchantAssociatedModels(String merchantId) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': merchantId};

      final response = await apiClient.post(
        ApiConstants.getAllModelsAssociatedWithMerchantUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => ModelCountItem.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<({bool success, String message})> createMaxDeviceCountRequest({
    required String merchantId,
    required int requestedDeviceMaxCount,
  }) async {
    try {
      final body = {
        'apiInContext': {
          'inputRefId': 'WEB',
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
        'moduleId': merchantId,
        'moduleType': 'MERCHANT',
        'requestedDeviceMaxCount': requestedDeviceMaxCount,
      };

      final response = await apiClient.post(
        ApiConstants.createMaxDeviceCountRequestUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final apiOutContext = response.data['apiOutContext'];
        if (apiOutContext is Map<String, dynamic>) {
          final code = apiOutContext['code'] as String? ?? '';
          final message = apiOutContext['message'] as String? ?? '';
          if (code == '0000') {
            return (success: true, message: message.isNotEmpty ? message : 'MaxDeviceCountRequest Created Successfully');
          } else {
            return (success: false, message: message.isNotEmpty ? message : 'Request failed');
          }
        }
      }
      return (success: false, message: 'Failed to create request');
    } catch (e) {
      return (success: false, message: e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim());
    }
  }

  @override
  Future<({bool success, String message})> createMaxRkiCountRequest({
    required String merchantId,
    required int requestedRkiMaxCount,
  }) async {
    try {
      final body = {
        'apiInContext': {
          'inputRefId': 'WEB',
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
        'moduleId': merchantId,
        'moduleType': 'MERCHANT',
        'requestedRkiMaxCount': requestedRkiMaxCount,
      };

      final response = await apiClient.post(
        ApiConstants.createMaxRkiCountRequestUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final apiOutContext = response.data['apiOutContext'];
        if (apiOutContext is Map<String, dynamic>) {
          final code = apiOutContext['code']?.toString() ?? '';
          final message = apiOutContext['message']?.toString() ?? '';
          if (code == '0000') {
            return (
              success: true,
              message: message.isNotEmpty ? message : 'Max RKI Count Request Created Successfully',
            );
          } else {
            return (success: false, message: message.isNotEmpty ? message : 'Request failed');
          }
        }
      }
      return (success: false, message: 'Failed to update Max RKI Count');
    } catch (e) {
      return (success: false, message: e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim());
    }
  }

  @override
  Future<({bool success, String message})> addMerchant({
    required String name,
    required String email,
    required String phone,
    required String merchantGivenId,
    required String contactName,
    required String isOtpRequired,
    required String maxDeviceCount,
    required String maxRkiCount,
  }) async {
    try {
      final body = _buildApiInContext();
      body['merchantInfo'] = {
        'name': name,
        'email': email,
        'phone': phone,
        'merchantGivenId': merchantGivenId,
        'contactName': contactName,
        'isOtpRequired': isOtpRequired,
        'maxDeviceCount': maxDeviceCount,
        'maxRkiCount': maxRkiCount,
      };
      body['eventType'] = 'MERCHANT';
      body['eventSubType'] = 'CREATE';

      final response = await apiClient.post(
        ApiConstants.addMerchantUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final apiOutContext = response.data['apiOutContext'];
        if (apiOutContext is Map<String, dynamic>) {
          final code = apiOutContext['code']?.toString() ?? '';
          final message = apiOutContext['message']?.toString() ?? '';
          if (code == '0000') {
            return (
              success: true,
              message: message.isNotEmpty ? message : 'Merchant Created Successfully',
            );
          }
          return (
            success: false,
            message: message.isNotEmpty ? message : 'Failed to create merchant',
          );
        }
      }
      return (success: false, message: 'Failed to create merchant');
    } catch (e) {
      return (
        success: false,
        message: e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim(),
      );
    }
  }

  @override
  Future<({bool success, String message})> updateMerchant({
    required String id,
    required String phone,
    required String contactName,
    required String isOtpRequired,
  }) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': id};
      body['phone'] = phone;
      body['contactName'] = contactName;
      body['isOtpRequired'] = isOtpRequired;

      final response = await apiClient.post(
        ApiConstants.updateMerchantUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final apiOutContext = response.data['apiOutContext'];
        if (apiOutContext is Map<String, dynamic>) {
          final code = apiOutContext['code']?.toString() ?? '';
          final message = apiOutContext['message']?.toString() ?? '';
          if (code == '0000') {
            return (
              success: true,
              message: message.isNotEmpty ? message : 'Merchant updated successfully',
            );
          }
          return (
            success: false,
            message: message.isNotEmpty ? message : 'Failed to update merchant',
          );
        }
      }
      return (success: false, message: 'Failed to update merchant');
    } catch (e) {
      return (
        success: false,
        message: e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim(),
      );
    }
  }

  @override
  Future<({bool success, String message})> deleteMerchant(String id) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': id};

      final response = await apiClient.post(
        ApiConstants.deleteMerchantUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final apiOutContext = response.data['apiOutContext'];
        if (apiOutContext is Map<String, dynamic>) {
          final code = apiOutContext['code']?.toString() ?? '';
          final message = apiOutContext['message']?.toString() ?? '';
          if (code == '0000') {
            return (
              success: true,
              message: message.isNotEmpty ? message : 'Merchant deleted successfully',
            );
          }
          return (
            success: false,
            message: message.isNotEmpty ? message : 'Failed to delete merchant',
          );
        }
      }
      return (success: false, message: 'Failed to delete merchant');
    } catch (e) {
      return (
        success: false,
        message: e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim(),
      );
    }
  }

  @override
  Future<({bool success, String message})> addStore({
    required String name,
    required String contactEmail,
    required String contactPhone,
    required String contactName,
    required String merchantId,
    required String merchantName,
    required String area,
    required String pinCode,
    required String state,
    required String locality,
    required String heartBeatTimeInterval,
    required String maxDeviceCount,
  }) async {
    try {
      final body = _buildApiInContext();
      body['storeInfo'] = {
        'name': name,
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
        'contactName': contactName,
        'merchantId': merchantId,
        'merchantName': merchantName,
        'area': area,
        'pinCode': pinCode,
        'state': state,
        'locality': locality,
        'heartBeatTimeInterval': heartBeatTimeInterval,
        'maxDeviceCount': maxDeviceCount,
      };
      body['eventType'] = 'STORE';
      body['eventSubType'] = 'CREATE';

      final response = await apiClient.post(
        ApiConstants.addStoreUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final apiOutContext = response.data['apiOutContext'];
        if (apiOutContext is Map<String, dynamic>) {
          final code = apiOutContext['code'] as String? ?? '';
          final message = apiOutContext['message'] as String? ?? '';
          if (code == '0000') {
            return (success: true, message: message.isNotEmpty ? message : 'Store Created Successfully');
          } else {
            return (success: false, message: message.isNotEmpty ? message : 'Failed to create store');
          }
        }
      }
      return (success: false, message: 'Failed to create store');
    } catch (e) {
      return (success: false, message: e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim());
    }
  }

  @override
  Future<List<DeviceItemModel>> fetchMerchantDevices(String merchantId) async {
    try {
      final response = await apiClient.post(
        ApiConstants.getAllDevicesUrl,
        data: _buildApiInContext(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          final allDevices = rawList.map((item) => DeviceItemModel.fromJson(item as Map<String, dynamic>)).toList();
          if (merchantId.isNotEmpty) {
            final filtered = allDevices.where((d) => d.merchantId == merchantId).toList();
            return filtered.isNotEmpty ? filtered : allDevices;
          }
          return allDevices;
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<DeviceItemModel>> fetchDevicesByStoreId(String storeId) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': storeId};

      final response = await apiClient.post(
        ApiConstants.getAllDevicesByStoreIdUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => DeviceItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<ModelCountItem>> fetchModelsByStoreId(String storeId) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': storeId};

      final response = await apiClient.post(
        ApiConstants.getAllModelsAssociatedWithStoreUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => ModelCountItem.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<PackageFileItemModel>> fetchPackageFilesByMerchantId(String merchantId) async {
    try {
      final body = _buildApiInContext();
      body['gtmsCommonRequest'] = {'id': merchantId};

      final response = await apiClient.post(
        ApiConstants.getPackageFilesByMerchantIdUrl,
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data['outputData'];
        if (rawList is List) {
          return rawList.map((item) => PackageFileItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
