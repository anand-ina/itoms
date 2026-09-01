import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../device_management/data/models/model_item_model.dart';
import '../../data/models/model_action_responses_model.dart';
import '../../domain/repositories/i_model_management_repository.dart';
import 'model_management_state.dart';

class ModelManagementCubit extends Cubit<ModelManagementState> {
  final IModelManagementRepository repository;
  static const int _pageSize = 10;

  ModelManagementCubit({required this.repository}) : super(ModelManagementInitial());

  Future<void> fetchModels() async {
    emit(ModelManagementLoading());
    try {
      final response = await repository.fetchAllModels();
      if (!response.isSuccess) {
        emit(ModelManagementError(response.message));
        return;
      }

      final allList = response.models;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is ModelManagementLoaded
          ? (state as ModelManagementLoaded).visibleColumns
          : ModelManagementLoaded.defaultColumns;

      emit(ModelManagementLoaded(
        allModels: allList,
        displayedModels: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(ModelManagementError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreModels() {
    if (state is! ModelManagementLoaded) return;
    final currentState = state as ModelManagementLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(currentState.allModels, currentState.searchQuery);
    final currentCount = currentState.displayedModels.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedModels: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  void searchModels(String query) {
    if (state is! ModelManagementLoaded) return;
    final currentState = state as ModelManagementLoaded;

    final filteredList = _getFilteredList(currentState.allModels, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedModels: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<ModelItemModel> _getFilteredList(List<ModelItemModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.name.toLowerCase().contains(q) ||
          item.oem.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();
  }

  void toggleModelSelection(String id) {
    if (state is! ModelManagementLoaded) return;
    final currentState = state as ModelManagementLoaded;

    final newSelected = Set<String>.from(currentState.selectedModelIds);
    if (newSelected.contains(id)) {
      newSelected.remove(id);
    } else {
      newSelected.add(id);
    }

    emit(currentState.copyWith(selectedModelIds: newSelected));
  }

  void toggleColumnVisibility(String column) {
    if (state is! ModelManagementLoaded) return;
    final currentState = state as ModelManagementLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! ModelManagementLoaded) return;
    final currentState = state as ModelManagementLoaded;

    final newCols = enableAll ? Set<String>.from(ModelManagementLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<ModelActionResponseModel> createModelRecord({
    required String name,
    required String oem,
    required String description,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    final response = await repository.addModel(
      name: name,
      oem: oem,
      description: description,
      filePath: filePath,
      fileBytes: fileBytes,
      fileName: fileName,
    );
    if (response.isSuccess) {
      await fetchModels();
    }
    return response;
  }

  Future<ModelActionResponseModel> updateModelRecord({
    required String id,
    required String name,
    required String oem,
    required String description,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    final response = await repository.updateModel(
      id: id,
      name: name,
      oem: oem,
      description: description,
      filePath: filePath,
      fileBytes: fileBytes,
      fileName: fileName,
    );
    if (response.isSuccess) {
      await fetchModels();
    }
    return response;
  }

  Future<ModelActionResponseModel> deleteModelRecord(String id) async {
    final response = await repository.deleteModel(id);
    if (response.isSuccess) {
      await fetchModels();
    }
    return response;
  }
}
