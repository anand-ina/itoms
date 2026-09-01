import '../../../device_management/data/models/model_item_model.dart';

abstract class ModelManagementState {
  const ModelManagementState();
}

class ModelManagementInitial extends ModelManagementState {}

class ModelManagementLoading extends ModelManagementState {}

class ModelManagementLoaded extends ModelManagementState {
  final List<ModelItemModel> allModels;
  final List<ModelItemModel> displayedModels;
  final Set<String> selectedModelIds;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Model Name',
    'OEM',
    'Description',
    'Created Date',
    'Actions',
  };

  const ModelManagementLoaded({
    required this.allModels,
    required this.displayedModels,
    this.selectedModelIds = const {},
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  ModelManagementLoaded copyWith({
    List<ModelItemModel>? allModels,
    List<ModelItemModel>? displayedModels,
    Set<String>? selectedModelIds,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return ModelManagementLoaded(
      allModels: allModels ?? this.allModels,
      displayedModels: displayedModels ?? this.displayedModels,
      selectedModelIds: selectedModelIds ?? this.selectedModelIds,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class ModelManagementError extends ModelManagementState {
  final String message;
  const ModelManagementError(this.message);
}
