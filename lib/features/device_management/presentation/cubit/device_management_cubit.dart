import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/device_action_responses_model.dart';
import '../../data/models/device_item_model.dart';
import '../../data/models/store_item_model.dart';
import '../../domain/repositories/i_device_management_repository.dart';
import 'device_management_state.dart';

class DeviceManagementCubit extends Cubit<DeviceManagementState> {
  final IDeviceManagementRepository repository;
  static const int _pageSize = 10;

  DeviceManagementCubit({required this.repository}) : super(DeviceManagementInitial());

  Future<void> fetchDevices() async {
    emit(DeviceManagementLoading());
    try {
      final results = await Future.wait([
        repository.fetchAllDevices(),
        repository.fetchAllMerchants(),
        repository.fetchAllModels(),
        repository.fetchAllAcquirers(),
      ]);

      final devicesResponse = results[0] as dynamic;
      final merchants = results[1] as dynamic;
      final models = results[2] as dynamic;
      final acquirers = results[3] as dynamic;

      final allList = (devicesResponse.devices as List<DeviceItemModel>);
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is DeviceManagementLoaded
          ? (state as DeviceManagementLoaded).visibleColumns
          : DeviceManagementLoaded.defaultColumns;

      emit(DeviceManagementLoaded(
        allDevices: allList,
        displayedDevices: initialDisplayed,
        merchants: merchants,
        models: models,
        acquirers: acquirers,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(DeviceManagementError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreDevices() {
    if (state is! DeviceManagementLoaded) return;
    final currentState = state as DeviceManagementLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(currentState.allDevices, currentState.searchQuery);
    final currentCount = currentState.displayedDevices.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedDevices: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  void searchDevices(String query) {
    if (state is! DeviceManagementLoaded) return;
    final currentState = state as DeviceManagementLoaded;

    final filteredList = _getFilteredList(currentState.allDevices, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedDevices: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<DeviceItemModel> _getFilteredList(List<DeviceItemModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.serialNumber.toLowerCase().contains(q) ||
          item.modelName.toLowerCase().contains(q) ||
          item.storeName.toLowerCase().contains(q) ||
          item.merchantName.toLowerCase().contains(q) ||
          item.terminalId.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
    }).toList();
  }

  void toggleDeviceSelection(String id) {
    if (state is! DeviceManagementLoaded) return;
    final currentState = state as DeviceManagementLoaded;

    final newSelected = Set<String>.from(currentState.selectedDeviceIds);
    if (newSelected.contains(id)) {
      newSelected.remove(id);
    } else {
      newSelected.add(id);
    }

    emit(currentState.copyWith(selectedDeviceIds: newSelected));
  }

  void clearSelection() {
    if (state is! DeviceManagementLoaded) return;
    final currentState = state as DeviceManagementLoaded;
    if (currentState.selectedDeviceIds.isEmpty) return;
    emit(currentState.copyWith(selectedDeviceIds: {}));
  }

  void toggleColumnVisibility(String column) {
    if (state is! DeviceManagementLoaded) return;
    final currentState = state as DeviceManagementLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! DeviceManagementLoaded) return;
    final currentState = state as DeviceManagementLoaded;

    final newCols = enableAll ? Set<String>.from(DeviceManagementLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<List<StoreItemModel>> fetchStoresForMerchant(String merchantId) async {
    try {
      final stores = await repository.fetchMerchantAssociatedStores(merchantId);
      if (state is DeviceManagementLoaded) {
        final currentState = state as DeviceManagementLoaded;
        emit(currentState.copyWith(merchantStores: stores));
      }
      return stores;
    } catch (_) {
      return [];
    }
  }

  Future<bool> toggleDeviceBlockStatus(DeviceItemModel device, bool shouldBlock) async {
    final res = await repository.bulkBlockOrUnblockDevices([device.serialNumber], shouldBlock);
    if (res.isSuccess) {
      await fetchDevices();
    }
    return res.isSuccess;
  }

  Future<BulkBlockOrUnblockResponseModel> bulkBlockOrUnblock(
    List<String> serialNumbers,
    bool isBlock,
  ) async {
    final res = await repository.bulkBlockOrUnblockDevices(serialNumbers, isBlock);
    if (res.isSuccess) {
      if (state is DeviceManagementLoaded) {
        emit((state as DeviceManagementLoaded).copyWith(selectedDeviceIds: {}));
      }
      await fetchDevices();
    }
    return res;
  }

  Future<DeleteDevicesResponseModel> deleteSelectedDevicesToReduceMaxCount(
    List<String> serialNumbers,
  ) async {
    final res = await repository.deleteDevicesToReduceMaxCount(serialNumbers);
    if (res.isSuccess) {
      if (state is DeviceManagementLoaded) {
        emit((state as DeviceManagementLoaded).copyWith(selectedDeviceIds: {}));
      }
      await fetchDevices();
    }
    return res;
  }

  Future<DeviceSwapResponseModel> swapDevice(
    String id,
    String serialNumber,
    String terminalId,
  ) async {
    final res = await repository.swapDevice(id, serialNumber, terminalId);
    if (res.isSuccess) {
      await fetchDevices();
    }
    return res;
  }

  Future<({bool success, String message})> createDevice(
    Map<String, dynamic> deviceInfo,
  ) async {
    final res = await repository.addDevice(deviceInfo);
    if (res.success) {
      await fetchDevices();
    }
    return res;
  }

  Future<({bool success, String message})> updateDeviceDetails(
    String id,
    Map<String, dynamic> deviceInfo,
  ) async {
    final res = await repository.updateDevice(id, deviceInfo);
    if (res.success) {
      await fetchDevices();
    }
    return res;
  }

  Future<bool> deleteDeviceRecord(String id) async {
    final success = await repository.deleteDevice(id);
    if (success) {
      await fetchDevices();
    }
    return success;
  }
}
