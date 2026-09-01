import '../../data/models/max_device_count_request_model.dart';

abstract class AllRequestsState {
  const AllRequestsState();
}

class AllRequestsInitial extends AllRequestsState {}

class AllRequestsLoading extends AllRequestsState {}

class AllRequestsLoaded extends AllRequestsState {
  final List<MaxDeviceCountRequestModel> allRequests;
  final List<MaxDeviceCountRequestModel> displayedRequests;
  final String activeTab; // 'All', 'Pending', 'Approved', 'Rejected'
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Module Type',
    'Module Name',
    'ID',
    'Status',
    'Current Count',
    'Requested Count',
    'Created Date',
  };

  const AllRequestsLoaded({
    required this.allRequests,
    required this.displayedRequests,
    this.activeTab = 'All',
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  AllRequestsLoaded copyWith({
    List<MaxDeviceCountRequestModel>? allRequests,
    List<MaxDeviceCountRequestModel>? displayedRequests,
    String? activeTab,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return AllRequestsLoaded(
      allRequests: allRequests ?? this.allRequests,
      displayedRequests: displayedRequests ?? this.displayedRequests,
      activeTab: activeTab ?? this.activeTab,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class AllRequestsError extends AllRequestsState {
  final String message;
  const AllRequestsError(this.message);
}
