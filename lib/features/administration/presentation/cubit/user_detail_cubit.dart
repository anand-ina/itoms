import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_detail_item_model.dart';
import '../../domain/repositories/i_user_management_repository.dart';
import 'user_detail_state.dart';

class UserDetailCubit extends Cubit<UserDetailState> {
  final IUserManagementRepository repository;

  UserDetailCubit({required this.repository}) : super(UserDetailInitial());

  Future<void> fetchUserDetailsAndRoles(UserDetailItemModel user) async {
    emit(UserDetailLoading());
    try {
      final results = await Future.wait([
        repository.fetchClientRoles(),
        repository.fetchUserRoles(user.id),
      ]);

      final allRolesResponse = results[0];
      final userRolesResponse = results[1];

      emit(
        UserDetailLoaded(
          user: user,
          allClientRoles: allRolesResponse.clientRolesList,
          userRoles: userRolesResponse.clientRolesList,
          selectedRoleIds: const {},
        ),
      );
    } catch (e) {
      emit(UserDetailError(e.toString().replaceAll('AppException:', '').trim()));
    }
  }

  void toggleRoleSelection(String roleId) {
    final currentState = state;
    if (currentState is UserDetailLoaded) {
      final updatedSet = Set<String>.from(currentState.selectedRoleIds);
      if (updatedSet.contains(roleId)) {
        updatedSet.remove(roleId);
      } else {
        updatedSet.add(roleId);
      }
      emit(currentState.copyWith(selectedRoleIds: updatedSet));
    }
  }

  Future<void> unassignSelectedRoles() async {
    final currentState = state;
    if (currentState is UserDetailLoaded && currentState.selectedRoleIds.isNotEmpty) {
      emit(currentState.copyWith(isActionLoading: true));

      final rolesToUnassign = currentState.allClientRoles
          .where((r) => currentState.selectedRoleIds.contains(r.id))
          .map((r) => {'id': r.id, 'name': r.name})
          .toList();

      try {
        await repository.unassignClientRoles(
          userId: currentState.user.id,
          clientRoleData: rolesToUnassign,
        );

        // Refresh roles
        final userRolesResponse = await repository.fetchUserRoles(currentState.user.id);

        emit(
          currentState.copyWith(
            userRoles: userRolesResponse.clientRolesList,
            selectedRoleIds: const {},
            isActionLoading: false,
            actionMessage: 'Client role unassigned successfully',
          ),
        );
      } catch (e) {
        emit(currentState.copyWith(
          isActionLoading: false,
          actionMessage: 'Failed to unassign role: ${e.toString().replaceAll('AppException:', '').trim()}',
        ));
      }
    }
  }

  Future<bool> assignRoles(List<Map<String, dynamic>> rolesToAssign) async {
    final currentState = state;
    if (currentState is UserDetailLoaded) {
      emit(currentState.copyWith(isActionLoading: true));

      try {
        await repository.assignClientRoles(
          userId: currentState.user.id,
          assignRoleData: rolesToAssign,
        );

        // Refresh roles
        final userRolesResponse = await repository.fetchUserRoles(currentState.user.id);

        emit(
          currentState.copyWith(
            userRoles: userRolesResponse.clientRolesList,
            selectedRoleIds: const {},
            isActionLoading: false,
            actionMessage: 'Client Role assigned to user Successfully',
          ),
        );
        return true;
      } catch (e) {
        emit(currentState.copyWith(
          isActionLoading: false,
          actionMessage: 'Failed to assign role: ${e.toString().replaceAll('AppException:', '').trim()}',
        ));
        return false;
      }
    }
    return false;
  }
}
