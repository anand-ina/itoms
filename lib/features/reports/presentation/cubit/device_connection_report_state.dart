import '../../data/models/device_connection_item_model.dart';

abstract class DeviceConnectionReportState {
  const DeviceConnectionReportState();
}

class DeviceConnectionReportInitial extends DeviceConnectionReportState {}

class DeviceConnectionReportLoading extends DeviceConnectionReportState {}

class DeviceConnectionReportLoaded extends DeviceConnectionReportState {
  final List<DeviceConnectionItemModel> allReports;
  final List<DeviceConnectionItemModel> displayedReports;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Serial Number',
    'Merchant Name',
    'Store Name',
    'Model Name',
    'Terminal Id',
    'Online Status',
    'Last Connected Time',
  };

  const DeviceConnectionReportLoaded({
    required this.allReports,
    required this.displayedReports,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  DeviceConnectionReportLoaded copyWith({
    List<DeviceConnectionItemModel>? allReports,
    List<DeviceConnectionItemModel>? displayedReports,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return DeviceConnectionReportLoaded(
      allReports: allReports ?? this.allReports,
      displayedReports: displayedReports ?? this.displayedReports,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class DeviceConnectionReportError extends DeviceConnectionReportState {
  final String message;
  const DeviceConnectionReportError(this.message);
}
