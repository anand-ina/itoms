import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/rki_key_action_status_model.dart';
import '../../domain/repositories/i_reports_repository.dart';
import 'rki_keys_status_state.dart';

class RkiKeysStatusCubit extends Cubit<RkiKeysStatusState> {
  final IReportsRepository repository;
  static const int _pageSize = 10;

  RkiKeysStatusCubit({required this.repository}) : super(RkiKeysStatusInitial());

  Future<void> fetchItems() async {
    emit(RkiKeysStatusLoading());
    try {
      final response = await repository.fetchRkiKeysActionStatus();
      if (!response.isSuccess) {
        emit(RkiKeysStatusError(response.message));
        return;
      }

      final allList = response.items;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is RkiKeysStatusLoaded
          ? (state as RkiKeysStatusLoaded).visibleColumns
          : RkiKeysStatusLoaded.defaultColumns;

      emit(RkiKeysStatusLoaded(
        allItems: allList,
        displayedItems: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(RkiKeysStatusError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreItems() {
    if (state is! RkiKeysStatusLoaded) return;
    final currentState = state as RkiKeysStatusLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(currentState.allItems, currentState.searchQuery);
    final currentCount = currentState.displayedItems.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedItems: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  void searchItems(String query) {
    if (state is! RkiKeysStatusLoaded) return;
    final currentState = state as RkiKeysStatusLoaded;

    final filteredList = _getFilteredList(currentState.allItems, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedItems: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<RkiKeyActionStatusModel> _getFilteredList(
      List<RkiKeyActionStatusModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.serialNumber.toLowerCase().contains(q) ||
          item.rkiActionType.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q) ||
          item.createdBy.toLowerCase().contains(q);
    }).toList();
  }

  void toggleColumnVisibility(String column) {
    if (state is! RkiKeysStatusLoaded) return;
    final currentState = state as RkiKeysStatusLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! RkiKeysStatusLoaded) return;
    final currentState = state as RkiKeysStatusLoaded;

    final newCols =
        enableAll ? Set<String>.from(RkiKeysStatusLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<String?> exportToExcel() async {
    if (state is! RkiKeysStatusLoaded) return null;
    final currentState = state as RkiKeysStatusLoaded;

    final items = currentState.allItems;
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('Serial Number,Action Type,Status,Created By,Created Time');

    for (final item in items) {
      final sn = item.serialNumber.replaceAll(',', ' ');
      final act = item.rkiActionType.replaceAll(',', ' ');
      final st = item.status.replaceAll(',', ' ');
      final cb = item.createdBy.replaceAll(',', ' ');
      final ct = item.formattedCreatedDate.replaceAll(',', ' ');
      buffer.writeln('$sn,$act,$st,$cb,$ct');
    }

    try {
      final fileName = 'rki_keys_status_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '/sdcard/Download/$fileName';
      final file = File(path);
      await file.writeAsString(buffer.toString());
      return path;
    } catch (_) {
      return 'Downloaded to device Downloads folder';
    }
  }
}
