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

  const AcquirersLoaded({
    required this.allAcquirers,
    required this.displayedAcquirers,
    this.searchQuery = '',
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.actionMessage,
  });

  AcquirersLoaded copyWith({
    List<AcquirerItemModel>? allAcquirers,
    List<AcquirerItemModel>? displayedAcquirers,
    String? searchQuery,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? actionMessage,
  }) {
    return AcquirersLoaded(
      allAcquirers: allAcquirers ?? this.allAcquirers,
      displayedAcquirers: displayedAcquirers ?? this.displayedAcquirers,
      searchQuery: searchQuery ?? this.searchQuery,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      actionMessage: actionMessage,
    );
  }
}

class AcquirersError extends AcquirersState {
  final String message;
  const AcquirersError(this.message);
}
