import '../../data/models/device_swap_report_model.dart';

abstract class SwapDeviceStatusState {
  const SwapDeviceStatusState();
}

class SwapDeviceStatusInitial extends SwapDeviceStatusState {}

class SwapDeviceStatusLoading extends SwapDeviceStatusState {}

class SwapDeviceStatusLoaded extends SwapDeviceStatusState {
  final List<DeviceSwapReportModel> allReports;
  final List<DeviceSwapReportModel> displayedReports;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Current Serial Number',
    'Swapped Out Serial Number',
    'Current Terminal Id',
    'Swapped Out Terminal Id',
    'Swapped On',
  };

  const SwapDeviceStatusLoaded({
    required this.allReports,
    required this.displayedReports,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  SwapDeviceStatusLoaded copyWith({
    List<DeviceSwapReportModel>? allReports,
    List<DeviceSwapReportModel>? displayedReports,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return SwapDeviceStatusLoaded(
      allReports: allReports ?? this.allReports,
      displayedReports: displayedReports ?? this.displayedReports,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class SwapDeviceStatusError extends SwapDeviceStatusState {
  final String message;
  const SwapDeviceStatusError(this.message);
}
