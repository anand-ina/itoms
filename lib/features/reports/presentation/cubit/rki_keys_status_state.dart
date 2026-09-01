import '../../data/models/rki_key_action_status_model.dart';

abstract class RkiKeysStatusState {
  const RkiKeysStatusState();
}

class RkiKeysStatusInitial extends RkiKeysStatusState {}

class RkiKeysStatusLoading extends RkiKeysStatusState {}

class RkiKeysStatusLoaded extends RkiKeysStatusState {
  final List<RkiKeyActionStatusModel> allItems;
  final List<RkiKeyActionStatusModel> displayedItems;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Serial Number',
    'Action Type',
    'Status',
    'Created By',
    'Created Time',
  };

  const RkiKeysStatusLoaded({
    required this.allItems,
    required this.displayedItems,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  RkiKeysStatusLoaded copyWith({
    List<RkiKeyActionStatusModel>? allItems,
    List<RkiKeyActionStatusModel>? displayedItems,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return RkiKeysStatusLoaded(
      allItems: allItems ?? this.allItems,
      displayedItems: displayedItems ?? this.displayedItems,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class RkiKeysStatusError extends RkiKeysStatusState {
  final String message;
  const RkiKeysStatusError(this.message);
}
