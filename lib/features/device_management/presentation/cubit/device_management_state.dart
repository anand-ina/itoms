import '../../../acquirers/data/models/acquirer_item_model.dart';
import '../../data/models/device_item_model.dart';
import '../../data/models/merchant_item_model.dart';
import '../../data/models/model_item_model.dart';
import '../../data/models/store_item_model.dart';

abstract class DeviceManagementState {
  const DeviceManagementState();
}

class DeviceManagementInitial extends DeviceManagementState {}

class DeviceManagementLoading extends DeviceManagementState {}

class DeviceManagementLoaded extends DeviceManagementState {
  final List<DeviceItemModel> allDevices;
  final List<DeviceItemModel> displayedDevices;
  final List<MerchantItemModel> merchants;
  final List<ModelItemModel> models;
  final List<AcquirerItemModel> acquirers;
  final List<StoreItemModel> merchantStores;
  final Set<String> selectedDeviceIds;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Serial Number',
    'Model',
    'Terminal ID',
    'Status',
    'Created Date',
    'Block Status',
    'Actions',
  };

  const DeviceManagementLoaded({
    required this.allDevices,
    required this.displayedDevices,
    required this.merchants,
    required this.models,
    required this.acquirers,
    this.merchantStores = const [],
    this.selectedDeviceIds = const {},
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  DeviceManagementLoaded copyWith({
    List<DeviceItemModel>? allDevices,
    List<DeviceItemModel>? displayedDevices,
    List<MerchantItemModel>? merchants,
    List<ModelItemModel>? models,
    List<AcquirerItemModel>? acquirers,
    List<StoreItemModel>? merchantStores,
    Set<String>? selectedDeviceIds,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return DeviceManagementLoaded(
      allDevices: allDevices ?? this.allDevices,
      displayedDevices: displayedDevices ?? this.displayedDevices,
      merchants: merchants ?? this.merchants,
      models: models ?? this.models,
      acquirers: acquirers ?? this.acquirers,
      merchantStores: merchantStores ?? this.merchantStores,
      selectedDeviceIds: selectedDeviceIds ?? this.selectedDeviceIds,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class DeviceManagementError extends DeviceManagementState {
  final String message;
  const DeviceManagementError(this.message);
}
