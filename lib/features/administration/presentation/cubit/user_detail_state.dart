import 'package:equatable/equatable.dart';
import '../../data/models/client_role_item_model.dart';
import '../../data/models/user_detail_item_model.dart';

abstract class UserDetailState extends Equatable {
  const UserDetailState();

  @override
  List<Object?> get props => [];
}

class UserDetailInitial extends UserDetailState {}

class UserDetailLoading extends UserDetailState {}

class UserDetailLoaded extends UserDetailState {
  final UserDetailItemModel user;
  final List<ClientRoleItemModel> allClientRoles;
  final List<ClientRoleItemModel> userRoles;
  final Set<String> selectedRoleIds;
  final bool isActionLoading;
  final String? actionMessage;

  const UserDetailLoaded({
    required this.user,
    required this.allClientRoles,
    required this.userRoles,
    required this.selectedRoleIds,
    this.isActionLoading = false,
    this.actionMessage,
  });

  UserDetailLoaded copyWith({
    UserDetailItemModel? user,
    List<ClientRoleItemModel>? allClientRoles,
    List<ClientRoleItemModel>? userRoles,
    Set<String>? selectedRoleIds,
    bool? isActionLoading,
    String? actionMessage,
  }) {
    return UserDetailLoaded(
      user: user ?? this.user,
      allClientRoles: allClientRoles ?? this.allClientRoles,
      userRoles: userRoles ?? this.userRoles,
      selectedRoleIds: selectedRoleIds ?? this.selectedRoleIds,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      actionMessage: actionMessage,
    );
  }

  @override
  List<Object?> get props => [
        user,
        allClientRoles,
        userRoles,
        selectedRoleIds,
        isActionLoading,
        actionMessage,
      ];
}

class UserDetailError extends UserDetailState {
  final String message;

  const UserDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
