import '../../../acquirers/data/models/acquirer_item_model.dart';
import '../../data/models/devices_response_model.dart';
import '../../data/models/merchant_item_model.dart';
import '../../data/models/model_item_model.dart';
import '../../data/models/store_item_model.dart';

import '../../data/models/device_action_responses_model.dart';

abstract class IDeviceManagementRepository {
  Future<DevicesResponseModel> fetchAllDevices();
  Future<List<MerchantItemModel>> fetchAllMerchants();
  Future<List<ModelItemModel>> fetchAllModels();
  Future<List<AcquirerItemModel>> fetchAllAcquirers();
  Future<List<StoreItemModel>> fetchMerchantAssociatedStores(String merchantId);
  Future<({bool success, String message})> addDevice(Map<String, dynamic> deviceInfo);
  Future<({bool success, String message})> updateDevice(String id, Map<String, dynamic> deviceInfo);
  Future<bool> deleteDevice(String id);
  Future<DeleteDevicesResponseModel> deleteDevicesToReduceMaxCount(List<String> serialNumbers);
  Future<BulkBlockOrUnblockResponseModel> bulkBlockOrUnblockDevices(List<String> serialNumbers, bool isBlock);
  Future<DeviceSwapResponseModel> swapDevice(String deviceId, String serialNumber, String terminalId);
}
