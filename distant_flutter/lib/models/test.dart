import 'dart:convert';

class Test {
  final int id;
  final String title;
  final int lessonId;
  final bool isOpen;
  final List<Question> questions;

  Test({
    required this.id,
    required this.title,
    required this.lessonId,
    required this.isOpen,
    required this.questions,
  });

  factory Test.fromJson(Map<String, dynamic> json) {
    return Test(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      lessonId: json['lessonId'] ?? 0,
      isOpen: json['isOpen'] ?? false,
      questions: json['questions'] != null
          ? (json['questions'] as List).map((q) => Question.fromJson(q)).toList()
          : [],
    );
  }
}

class Question {
  final int id;
  final String text;
  final List<String> options;
  final String correctAnswer;
  final int testId;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswer,
    required this.testId,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    List<String> optionsList = [];
    if (json['options'] != null) {
      if (json['options'] is String) {
        // Если options это JSON строка, парсим её
        try {
          optionsList = List<String>.from(
            (jsonDecode(json['options']) as List).map((x) => x.toString()),
          );
        } catch (e) {
          optionsList = [];
        }
      } else if (json['options'] is List) {
        optionsList = List<String>.from(json['options']);
      }
    }

    return Question(
      id: json['id'] ?? 0,
      text: json['text'] ?? '',
      options: optionsList,
      correctAnswer: json['correctAnswer'] ?? '',
      testId: json['testId'] ?? 0,
    );
  }
}

