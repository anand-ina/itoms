import '../../data/models/package_file_item_model.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../../device_management/data/models/merchant_item_model.dart';
import '../../../device_management/data/models/store_item_model.dart';
import '../../../home/data/models/model_count_report_model.dart';

abstract class IMerchantRepository {
  Future<List<MerchantItemModel>> fetchAllMerchants();
  Future<List<StoreItemModel>> fetchAllStores();
  Future<MerchantItemModel?> fetchMerchantById(String merchantId);
  Future<List<StoreItemModel>> fetchMerchantAssociatedStores(String merchantId);
  Future<List<ModelCountItem>> fetchMerchantAssociatedModels(String merchantId);
  Future<List<DeviceItemModel>> fetchMerchantDevices(String merchantId);
  Future<List<DeviceItemModel>> fetchDevicesByStoreId(String storeId);
  Future<List<ModelCountItem>> fetchModelsByStoreId(String storeId);
  Future<List<PackageFileItemModel>> fetchPackageFilesByMerchantId(String merchantId);
  Future<({bool success, String message})> createMaxDeviceCountRequest({
    required String merchantId,
    required int requestedDeviceMaxCount,
  });
  Future<bool> addMerchant({
    required String name,
    required String email,
    required String phone,
    required String merchantGivenId,
    required String contactName,
    required String maxDeviceCount,
  });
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
  });
}
