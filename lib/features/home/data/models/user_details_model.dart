class UserDetailsModel {
  final List<String>? groups;
  final String? sub;
  final bool? emailVerified;
  final String? name;
  final String? preferredUsername;
  final String? givenName;
  final String? familyName;
  final String? email;

  UserDetailsModel({
    this.groups,
    this.sub,
    this.emailVerified,
    this.name,
    this.preferredUsername,
    this.givenName,
    this.familyName,
    this.email,
  });

  factory UserDetailsModel.fromJson(Map<String, dynamic> json) {
    final users = json['users'] as Map<String, dynamic>? ?? {};
    return UserDetailsModel(
      groups: users['groups'] != null ? List<String>.from(users['groups']) : null,
      sub: users['sub'] as String?,
      emailVerified: users['email_verified'] as bool?,
      name: users['name'] as String?,
      preferredUsername: users['preferred_username'] as String?,
      givenName: users['given_name'] as String?,
      familyName: users['family_name'] as String?,
      email: users['email'] as String?,
    );
  }
}
