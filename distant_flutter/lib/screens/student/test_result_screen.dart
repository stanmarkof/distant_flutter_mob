import 'package:flutter/material.dart';

class TestResultScreen extends StatelessWidget {
  final String testTitle;
  final int score;
  final int maxScore;

  const TestResultScreen({
    super.key,
    required this.testTitle,
    required this.score,
    required this.maxScore,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (score / maxScore * 100).round();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Результаты теста'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Вы прошли тест:',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                testTitle,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                'Ваш результат:',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              Text(
                '$score из $maxScore',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: percentage >= 70 ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '($percentage%)',
                style: TextStyle(
                  fontSize: 24,
                  color: percentage >= 70 ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  // Возвращаемся назад, сохраняя навигацию
                  Navigator.of(context).popUntil((route) => route.isFirst || route.settings.name == '/');
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'Вернуться к урокам',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

