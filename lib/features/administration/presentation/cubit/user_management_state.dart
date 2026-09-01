import 'package:equatable/equatable.dart';
import '../../data/models/user_detail_item_model.dart';

abstract class UserManagementState extends Equatable {
  const UserManagementState();

  @override
  List<Object?> get props => [];
}

class UserManagementInitial extends UserManagementState {}

class UserManagementLoading extends UserManagementState {}

class UserManagementLoaded extends UserManagementState {
  final List<UserDetailItemModel> displayedUsers;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final int currentFirst;

  // Visible Column Flags
  final bool showUserName;
  final bool showFirstName;
  final bool showLastName;
  final bool showEmail;
  final bool showStatus;

  const UserManagementLoaded({
    required this.displayedUsers,
    required this.totalCount,
    required this.hasMore,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.currentFirst = 0,
    this.showUserName = true,
    this.showFirstName = true,
    this.showLastName = true,
    this.showEmail = true,
    this.showStatus = true,
  });

  UserManagementLoaded copyWith({
    List<UserDetailItemModel>? displayedUsers,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    int? currentFirst,
    bool? showUserName,
    bool? showFirstName,
    bool? showLastName,
    bool? showEmail,
    bool? showStatus,
  }) {
    return UserManagementLoaded(
      displayedUsers: displayedUsers ?? this.displayedUsers,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      currentFirst: currentFirst ?? this.currentFirst,
      showUserName: showUserName ?? this.showUserName,
      showFirstName: showFirstName ?? this.showFirstName,
      showLastName: showLastName ?? this.showLastName,
      showEmail: showEmail ?? this.showEmail,
      showStatus: showStatus ?? this.showStatus,
    );
  }

  @override
  List<Object?> get props => [
        displayedUsers,
        totalCount,
        hasMore,
        isLoadingMore,
        searchQuery,
        currentFirst,
        showUserName,
        showFirstName,
        showLastName,
        showEmail,
        showStatus,
      ];
}

class UserManagementError extends UserManagementState {
  final String message;

  const UserManagementError(this.message);

  @override
  List<Object?> get props => [message];
}
