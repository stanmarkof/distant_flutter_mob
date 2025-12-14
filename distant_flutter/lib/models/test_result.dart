class TestResult {
  final String testTitle;
  final String lessonName;
  final int score;
  final int maxScore;

  TestResult({
    required this.testTitle,
    required this.lessonName,
    required this.score,
    required this.maxScore,
  });

  factory TestResult.fromJson(Map<String, dynamic> json) {
    return TestResult(
      testTitle: json['title'] ?? json['testTitle'] ?? '',
      lessonName: json['lesson'] ?? json['lessonName'] ?? '',
      score: json['score'] ?? 0,
      maxScore: json['maxScore'] ?? 0,
    );
  }
}

