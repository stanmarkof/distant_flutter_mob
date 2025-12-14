class Feedback {
  final int? id;
  final String userName;
  final String email;
  final String message;
  final DateTime? dateSubmitted;

  Feedback({
    this.id,
    required this.userName,
    required this.email,
    required this.message,
    this.dateSubmitted,
  });

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'email': email,
      'message': message,
    };
  }

  factory Feedback.fromJson(Map<String, dynamic> json) {
    return Feedback(
      id: json['id'],
      userName: json['userName'] ?? '',
      email: json['email'] ?? '',
      message: json['message'] ?? '',
      dateSubmitted: json['dateSubmitted'] != null
          ? DateTime.parse(json['dateSubmitted'])
          : null,
    );
  }
}

