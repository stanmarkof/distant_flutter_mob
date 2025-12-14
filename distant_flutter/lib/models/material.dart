class Material {
  final int id;
  final int lessonId;
  final String title;
  final String content;

  Material({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.content,
  });

  factory Material.fromJson(Map<String, dynamic> json) {
    return Material(
      id: json['id'] ?? 0,
      lessonId: json['lessonId'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
    );
  }
}

