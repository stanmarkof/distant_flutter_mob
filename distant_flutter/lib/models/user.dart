class User {
  final int id;
  final String userName;
  final String email;
  final String firstName;
  final String lastName;
  final String middleName;
  final String? role;
  final String? groupName;

  User({
    required this.id,
    required this.userName,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.middleName,
    this.role,
    this.groupName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      userName: json['userName'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      middleName: json['middleName'] ?? '',
      role: json['role'],
      groupName: json['groupName'],
    );
  }
}

