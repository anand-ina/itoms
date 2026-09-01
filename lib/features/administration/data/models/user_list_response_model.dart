import 'user_detail_item_model.dart';

class UserListResponseModel {
  final List<UserDetailItemModel> userDetailsList;
  final int totalNumberOfUsersCount;

  UserListResponseModel({
    required this.userDetailsList,
    required this.totalNumberOfUsersCount,
  });

  factory UserListResponseModel.fromJson(Map<String, dynamic> json) {
    final list = <UserDetailItemModel>[];
    if (json['userDetailsList'] != null && json['userDetailsList'] is List) {
      for (final item in (json['userDetailsList'] as List)) {
        if (item is Map<String, dynamic>) {
          list.add(UserDetailItemModel.fromJson(item));
        }
      }
    }

    return UserListResponseModel(
      userDetailsList: list,
      totalNumberOfUsersCount: (json['totalNumberOfUsersCount'] as num?)?.toInt() ?? list.length,
    );
  }
}
