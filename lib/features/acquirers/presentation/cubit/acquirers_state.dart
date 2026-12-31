import '../../data/models/acquirer_item_model.dart';

abstract class AcquirersState {
  const AcquirersState();
}

class AcquirersInitial extends AcquirersState {}

class AcquirersLoading extends AcquirersState {}

class AcquirersLoaded extends AcquirersState {
  final List<AcquirerItemModel> allAcquirers;
  final List<AcquirerItemModel> displayedAcquirers;
  final String searchQuery;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? actionMessage;
  final bool showAcquirerName;
  final bool showAcquirerConnection;
  final bool showCreatedDate;
  final bool showEdit;
  final bool showDelete;

  const AcquirersLoaded({
    required this.allAcquirers,
    required this.displayedAcquirers,
    this.searchQuery = '',
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.actionMessage,
    this.showAcquirerName = true,
    this.showAcquirerConnection = true,
    this.showCreatedDate = true,
    this.showEdit = true,
    this.showDelete = true,
  });

  AcquirersLoaded copyWith({
    List<AcquirerItemModel>? allAcquirers,
    List<AcquirerItemModel>? displayedAcquirers,
    String? searchQuery,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? actionMessage,
    bool? showAcquirerName,
    bool? showAcquirerConnection,
    bool? showCreatedDate,
    bool? showEdit,
    bool? showDelete,
  }) {
    return AcquirersLoaded(
      allAcquirers: allAcquirers ?? this.allAcquirers,
      displayedAcquirers: displayedAcquirers ?? this.displayedAcquirers,
      searchQuery: searchQuery ?? this.searchQuery,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      actionMessage: actionMessage,
      showAcquirerName: showAcquirerName ?? this.showAcquirerName,
      showAcquirerConnection: showAcquirerConnection ?? this.showAcquirerConnection,
      showCreatedDate: showCreatedDate ?? this.showCreatedDate,
      showEdit: showEdit ?? this.showEdit,
      showDelete: showDelete ?? this.showDelete,
    );
  }
}

class AcquirersError extends AcquirersState {
  final String message;
  const AcquirersError(this.message);
}
