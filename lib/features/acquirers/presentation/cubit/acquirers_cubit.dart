import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/acquirer_item_model.dart';
import '../../domain/repositories/i_acquirers_repository.dart';
import 'acquirers_state.dart';

class AcquirersCubit extends Cubit<AcquirersState> {
  final IAcquirersRepository repository;
  static const int _pageSize = 10;

  AcquirersCubit({required this.repository}) : super(AcquirersInitial());

  Future<void> fetchAcquirers() async {
    final prev = state is AcquirersLoaded ? state as AcquirersLoaded : null;
    emit(AcquirersLoading());
    try {
      final response = await repository.fetchAllAcquirers();
      final allList = response.acquirers;
      final searchQuery = prev?.searchQuery ?? '';
      final filteredList = _getFilteredList(allList, searchQuery);

      final initialDisplayed = filteredList.take(_pageSize).toList();
      emit(AcquirersLoaded(
        allAcquirers: allList,
        displayedAcquirers: initialDisplayed,
        searchQuery: searchQuery,
        hasReachedMax: initialDisplayed.length >= filteredList.length,
        showAcquirerName: prev?.showAcquirerName ?? true,
        showAcquirerConnection: prev?.showAcquirerConnection ?? true,
        showCreatedDate: prev?.showCreatedDate ?? true,
        showEdit: prev?.showEdit ?? true,
        showDelete: prev?.showDelete ?? true,
      ));
    } catch (e) {
      emit(AcquirersError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreAcquirers() {
    if (state is! AcquirersLoaded) return;
    final currentState = state as AcquirersLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(currentState.allAcquirers, currentState.searchQuery);
    final currentCount = currentState.displayedAcquirers.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedAcquirers: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  void searchAcquirers(String query) {
    if (state is! AcquirersLoaded) return;
    final currentState = state as AcquirersLoaded;

    final filteredList = _getFilteredList(currentState.allAcquirers, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedAcquirers: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<AcquirerItemModel> _getFilteredList(List<AcquirerItemModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.ppName.toLowerCase().contains(q) ||
          item.ppBaseUrl.toLowerCase().contains(q) ||
          item.city.toLowerCase().contains(q) ||
          item.address.toLowerCase().contains(q) ||
          item.ppId.toString().toLowerCase().contains(q) ||
          item.ppMwRequesterId.toLowerCase().contains(q);
    }).toList();
  }

  Future<bool> createAcquirer(Map<String, dynamic> info) async {
    final success = await repository.addAcquirer(info);
    if (success) {
      await fetchAcquirers();
    }
    return success;
  }

  Future<bool> updateAcquirerDetails(String id, Map<String, dynamic> info) async {
    final success = await repository.updateAcquirer(id, info);
    if (success) {
      await fetchAcquirers();
    }
    return success;
  }

  Future<bool> deleteAcquirerRecord(String id) async {
    final success = await repository.deleteAcquirer(id);
    if (success) {
      await fetchAcquirers();
    }
    return success;
  }

  void toggleColumnVisibility({
    bool? showAcquirerName,
    bool? showAcquirerConnection,
    bool? showCreatedDate,
    bool? showEdit,
    bool? showDelete,
  }) {
    if (state is! AcquirersLoaded) return;
    final currentState = state as AcquirersLoaded;
    emit(
      currentState.copyWith(
        showAcquirerName: showAcquirerName ?? currentState.showAcquirerName,
        showAcquirerConnection: showAcquirerConnection ?? currentState.showAcquirerConnection,
        showCreatedDate: showCreatedDate ?? currentState.showCreatedDate,
        showEdit: showEdit ?? currentState.showEdit,
        showDelete: showDelete ?? currentState.showDelete,
      ),
    );
  }
}
