import 'package:equatable/equatable.dart';
import '../../data/models/client_role_item_model.dart';

abstract class RoleManagementState extends Equatable {
  const RoleManagementState();

  @override
  List<Object?> get props => [];
}

class RoleManagementInitial extends RoleManagementState {}

class RoleManagementLoading extends RoleManagementState {}

class RoleManagementLoaded extends RoleManagementState {
  final List<ClientRoleItemModel> displayedRoles;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final int currentFirst;
  final String searchQuery;
  final bool showRoleName;
  final bool showRoleDescription;

  const RoleManagementLoaded({
    required this.displayedRoles,
    required this.totalCount,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.currentFirst = 0,
    this.searchQuery = '',
    this.showRoleName = true,
    this.showRoleDescription = true,
  });

  RoleManagementLoaded copyWith({
    List<ClientRoleItemModel>? displayedRoles,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    int? currentFirst,
    String? searchQuery,
    bool? showRoleName,
    bool? showRoleDescription,
  }) {
    return RoleManagementLoaded(
      displayedRoles: displayedRoles ?? this.displayedRoles,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentFirst: currentFirst ?? this.currentFirst,
      searchQuery: searchQuery ?? this.searchQuery,
      showRoleName: showRoleName ?? this.showRoleName,
      showRoleDescription: showRoleDescription ?? this.showRoleDescription,
    );
  }

  @override
  List<Object?> get props => [
        displayedRoles,
        totalCount,
        hasMore,
        isLoadingMore,
        currentFirst,
        searchQuery,
        showRoleName,
        showRoleDescription,
      ];
}

class RoleManagementError extends RoleManagementState {
  final String message;

  const RoleManagementError(this.message);

  @override
  List<Object?> get props => [message];
}
