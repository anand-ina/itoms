import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_detail_item_model.dart';
import '../../domain/repositories/i_user_management_repository.dart';
import 'user_management_state.dart';

class UserManagementCubit extends Cubit<UserManagementState> {
  final IUserManagementRepository repository;
  static const int pageSize = 10;

  UserManagementCubit({required this.repository}) : super(UserManagementInitial());

  Future<void> fetchUsers() async {
    emit(UserManagementLoading());
    try {
      final response = await repository.fetchAllUserDetails(
        first: 0,
        max: pageSize,
        name: '',
      );
      final users = response.userDetailsList;

      emit(
        UserManagementLoaded(
          displayedUsers: users,
          totalCount: response.totalNumberOfUsersCount,
          hasMore: users.length >= pageSize,
          currentFirst: 0,
        ),
      );
    } catch (e) {
      emit(UserManagementError(e.toString().replaceAll('AppException:', '').trim()));
    }
  }

  Future<void> loadMoreUsers() async {
    final currentState = state;
    if (currentState is UserManagementLoaded && currentState.hasMore && !currentState.isLoadingMore) {
      emit(currentState.copyWith(isLoadingMore: true));

      final nextFirst = currentState.currentFirst + pageSize;
      try {
        final response = await repository.fetchAllUserDetails(
          first: nextFirst,
          max: pageSize,
          name: currentState.searchQuery,
        );

        final newUsers = response.userDetailsList;
        final updatedDisplayed = List<UserDetailItemModel>.from(currentState.displayedUsers)..addAll(newUsers);

        emit(
          currentState.copyWith(
            displayedUsers: updatedDisplayed,
            totalCount: response.totalNumberOfUsersCount,
            currentFirst: nextFirst,
            hasMore: newUsers.length >= pageSize,
            isLoadingMore: false,
          ),
        );
      } catch (_) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> searchUsers(String query) async {
    final currentState = state;
    if (currentState is UserManagementLoaded) {
      try {
        final response = await repository.fetchAllUserDetails(
          first: 0,
          max: pageSize,
          name: query.trim(),
        );

        final users = response.userDetailsList;

        emit(
          currentState.copyWith(
            searchQuery: query.trim(),
            displayedUsers: users,
            totalCount: response.totalNumberOfUsersCount,
            currentFirst: 0,
            hasMore: users.length >= pageSize,
          ),
        );
      } catch (_) {}
    }
  }

  Future<bool> createNewUser({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String userType,
  }) async {
    try {
      await repository.createUser(
        username: username,
        email: email,
        firstName: firstName,
        lastName: lastName,
        userType: userType,
      );
      await fetchUsers();
      return true;
    } catch (_) {
      return false;
    }
  }

  void toggleUserStatus(String userId, bool enabled) {
    final currentState = state;
    if (currentState is UserManagementLoaded) {
      final updatedDisplayed = currentState.displayedUsers.map((user) {
        if (user.id == userId) {
          return user.copyWith(enabled: enabled);
        }
        return user;
      }).toList();

      emit(
        currentState.copyWith(
          displayedUsers: updatedDisplayed,
        ),
      );
    }
  }

  void toggleColumnVisibility({
    bool? showUserName,
    bool? showFirstName,
    bool? showLastName,
    bool? showEmail,
    bool? showStatus,
  }) {
    final currentState = state;
    if (currentState is UserManagementLoaded) {
      emit(
        currentState.copyWith(
          showUserName: showUserName ?? currentState.showUserName,
          showFirstName: showFirstName ?? currentState.showFirstName,
          showLastName: showLastName ?? currentState.showLastName,
          showEmail: showEmail ?? currentState.showEmail,
          showStatus: showStatus ?? currentState.showStatus,
        ),
      );
    }
  }
}
