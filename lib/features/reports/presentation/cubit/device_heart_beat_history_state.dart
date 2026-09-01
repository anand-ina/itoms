import '../../../device_management/data/models/device_item_model.dart';

abstract class DeviceHeartBeatHistoryState {
  const DeviceHeartBeatHistoryState();
}

class DeviceHeartBeatHistoryInitial extends DeviceHeartBeatHistoryState {}

class DeviceHeartBeatHistoryLoading extends DeviceHeartBeatHistoryState {}

class DeviceHeartBeatHistoryLoaded extends DeviceHeartBeatHistoryState {
  final List<DeviceItemModel> allDevices;
  final List<DeviceItemModel> displayedDevices;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Serial Number',
    'Merchant Name',
    'Store Name',
    'Model Name',
    'Created Time',
    'View list',
  };

  const DeviceHeartBeatHistoryLoaded({
    required this.allDevices,
    required this.displayedDevices,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  DeviceHeartBeatHistoryLoaded copyWith({
    List<DeviceItemModel>? allDevices,
    List<DeviceItemModel>? displayedDevices,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return DeviceHeartBeatHistoryLoaded(
      allDevices: allDevices ?? this.allDevices,
      displayedDevices: displayedDevices ?? this.displayedDevices,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class DeviceHeartBeatHistoryError extends DeviceHeartBeatHistoryState {
  final String message;
  const DeviceHeartBeatHistoryError(this.message);
}
