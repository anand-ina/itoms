import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/max_device_count_request_model.dart';
import '../../domain/repositories/i_reviews_repository.dart';
import 'all_requests_state.dart';

class AllRequestsCubit extends Cubit<AllRequestsState> {
  final IReviewsRepository repository;
  static const int _pageSize = 10;

  AllRequestsCubit({required this.repository}) : super(AllRequestsInitial());

  Future<void> fetchRequests() async {
    emit(AllRequestsLoading());
    try {
      final response = await repository.fetchAllRequests();
      if (!response.isSuccess) {
        emit(AllRequestsError(response.message));
        return;
      }

      final allList = response.requests;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is AllRequestsLoaded
          ? (state as AllRequestsLoaded).visibleColumns
          : AllRequestsLoaded.defaultColumns;

      emit(AllRequestsLoaded(
        allRequests: allList,
        displayedRequests: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(AllRequestsError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void changeTab(String tab) {
    if (state is! AllRequestsLoaded) return;
    final currentState = state as AllRequestsLoaded;

    final filteredList = _getFilteredList(
      currentState.allRequests,
      tab,
      currentState.searchQuery,
    );
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      activeTab: tab,
      displayedRequests: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  void searchRequests(String query) {
    if (state is! AllRequestsLoaded) return;
    final currentState = state as AllRequestsLoaded;

    final filteredList = _getFilteredList(
      currentState.allRequests,
      currentState.activeTab,
      query,
    );
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedRequests: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  void loadMoreRequests() {
    if (state is! AllRequestsLoaded) return;
    final currentState = state as AllRequestsLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(
      currentState.allRequests,
      currentState.activeTab,
      currentState.searchQuery,
    );
    final currentCount = currentState.displayedRequests.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedRequests: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  List<MaxDeviceCountRequestModel> _getFilteredList(
    List<MaxDeviceCountRequestModel> list,
    String tab,
    String query,
  ) {
    List<MaxDeviceCountRequestModel> result = list;

    // Filter by Tab
    if (tab != 'All') {
      final tabUpper = tab.toUpperCase();
      result = result
          .where((item) => item.maxDeviceCountRequestStatus.toUpperCase() == tabUpper)
          .toList();
    }

    // Filter by Query
    if (query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      result = result.where((item) {
        return item.moduleName.toLowerCase().contains(q) ||
            item.moduleType.toLowerCase().contains(q) ||
            item.id.toLowerCase().contains(q) ||
            item.createdBy.toLowerCase().contains(q) ||
            item.maxDeviceCountRequestStatus.toLowerCase().contains(q);
      }).toList();
    }

    return result;
  }

  void toggleColumnVisibility(String column) {
    if (state is! AllRequestsLoaded) return;
    final currentState = state as AllRequestsLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! AllRequestsLoaded) return;
    final currentState = state as AllRequestsLoaded;

    final newCols =
        enableAll ? Set<String>.from(AllRequestsLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }
}
