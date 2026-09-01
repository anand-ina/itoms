import '../../../device_management/data/models/device_item_model.dart';

abstract class SystemAuditReportState {
  const SystemAuditReportState();
}

class SystemAuditReportInitial extends SystemAuditReportState {}

class SystemAuditReportLoading extends SystemAuditReportState {}

class SystemAuditReportLoaded extends SystemAuditReportState {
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
    'View',
  };

  const SystemAuditReportLoaded({
    required this.allDevices,
    required this.displayedDevices,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  SystemAuditReportLoaded copyWith({
    List<DeviceItemModel>? allDevices,
    List<DeviceItemModel>? displayedDevices,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return SystemAuditReportLoaded(
      allDevices: allDevices ?? this.allDevices,
      displayedDevices: displayedDevices ?? this.displayedDevices,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class SystemAuditReportError extends SystemAuditReportState {
  final String message;
  const SystemAuditReportError(this.message);
}
