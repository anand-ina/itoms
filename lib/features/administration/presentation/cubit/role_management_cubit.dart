import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/client_role_item_model.dart';
import '../../domain/repositories/i_role_management_repository.dart';
import 'role_management_state.dart';

class RoleManagementCubit extends Cubit<RoleManagementState> {
  final IRoleManagementRepository repository;
  static const int pageSize = 10;

  RoleManagementCubit({required this.repository}) : super(RoleManagementInitial());

  Future<void> fetchRoles() async {
    emit(RoleManagementLoading());
    try {
      final response = await repository.fetchRoles(
        first: 0,
        max: pageSize,
        name: '',
      );
      final roles = response.clientRolesList;

      emit(
        RoleManagementLoaded(
          displayedRoles: roles,
          totalCount: response.totalNumberOfRolesCount,
          hasMore: roles.length >= pageSize,
          currentFirst: 0,
        ),
      );
    } catch (e) {
      emit(RoleManagementError(e.toString().replaceAll('AppException:', '').trim()));
    }
  }

  Future<void> loadMoreRoles() async {
    final currentState = state;
    if (currentState is RoleManagementLoaded && currentState.hasMore && !currentState.isLoadingMore) {
      emit(currentState.copyWith(isLoadingMore: true));

      final nextFirst = currentState.currentFirst + pageSize;
      try {
        final response = await repository.fetchRoles(
          first: nextFirst,
          max: pageSize,
          name: currentState.searchQuery,
        );

        final newRoles = response.clientRolesList;
        final updatedDisplayed = List<ClientRoleItemModel>.from(currentState.displayedRoles)..addAll(newRoles);

        emit(
          currentState.copyWith(
            displayedRoles: updatedDisplayed,
            totalCount: response.totalNumberOfRolesCount,
            currentFirst: nextFirst,
            hasMore: newRoles.length >= pageSize,
            isLoadingMore: false,
          ),
        );
      } catch (_) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> searchRoles(String query) async {
    final currentState = state;
    if (currentState is RoleManagementLoaded) {
      try {
        final response = await repository.fetchRoles(
          first: 0,
          max: pageSize,
          name: query.trim(),
        );

        final roles = response.clientRolesList;

        emit(
          currentState.copyWith(
            searchQuery: query.trim(),
            displayedRoles: roles,
            totalCount: response.totalNumberOfRolesCount,
            currentFirst: 0,
            hasMore: roles.length >= pageSize,
          ),
        );
      } catch (_) {}
    }
  }

  Future<bool> createRole({
    required String name,
    required String description,
  }) async {
    try {
      await repository.createRole(
        name: name,
        description: description,
      );
      await fetchRoles();
      return true;
    } catch (_) {
      return false;
    }
  }

  void toggleColumnVisibility({
    bool? showRoleName,
    bool? showRoleDescription,
  }) {
    final currentState = state;
    if (currentState is RoleManagementLoaded) {
      emit(
        currentState.copyWith(
          showRoleName: showRoleName ?? currentState.showRoleName,
          showRoleDescription: showRoleDescription ?? currentState.showRoleDescription,
        ),
      );
    }
  }
}
