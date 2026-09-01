class UserDetailItemModel {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final bool emailVerified;
  final bool enabled;

  UserDetailItemModel({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.emailVerified,
    required this.enabled,
  });

  factory UserDetailItemModel.fromJson(Map<String, dynamic> json) {
    return UserDetailItemModel(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      emailVerified: json['emailVerified'] as bool? ?? false,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  UserDetailItemModel copyWith({bool? enabled}) {
    return UserDetailItemModel(
      id: id,
      username: username,
      firstName: firstName,
      lastName: lastName,
      email: email,
      emailVerified: emailVerified,
      enabled: enabled ?? this.enabled,
    );
  }
}
