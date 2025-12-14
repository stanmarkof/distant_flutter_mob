class Lesson {
  final int id;
  final String name;
  final String? lecturerName;
  final int materialsCount;
  final int testsCount;
  final List<MaterialItem>? materials;
  final List<TestItem>? tests;

  Lesson({
    required this.id,
    required this.name,
    this.lecturerName,
    this.materialsCount = 0,
    this.testsCount = 0,
    this.materials,
    this.tests,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      lecturerName: json['lecturerName'],
      materialsCount: json['materialsCount'] ?? 0,
      testsCount: json['testsCount'] ?? 0,
      materials: json['materials'] != null
          ? (json['materials'] as List).map((m) => MaterialItem.fromJson(m)).toList()
          : null,
      tests: json['tests'] != null
          ? (json['tests'] as List).map((t) => TestItem.fromJson(t)).toList()
          : null,
    );
  }
}

class MaterialItem {
  final int id;
  final String title;

  MaterialItem({required this.id, required this.title});

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
    );
  }
}

class TestItem {
  final int id;
  final String title;
  final bool isOpen;

  TestItem({required this.id, required this.title, required this.isOpen});

  factory TestItem.fromJson(Map<String, dynamic> json) {
    return TestItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      isOpen: json['isOpen'] ?? false,
    );
  }
}

