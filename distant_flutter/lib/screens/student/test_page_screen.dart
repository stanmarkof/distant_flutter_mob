import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/test.dart';
import 'test_result_screen.dart';

class TestPageScreen extends StatefulWidget {
  final int testId;

  const TestPageScreen({super.key, required this.testId});

  @override
  State<TestPageScreen> createState() => _TestPageScreenState();
}

class _TestPageScreenState extends State<TestPageScreen> {
  Test? test;
  bool isLoading = true;
  bool testStarted = false;
  Map<int, String> answers = {};
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadTest();
  }

  Future<void> loadTest() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedTest = await apiService.getTest(widget.testId);
      setState(() {
        test = loadedTest;
        isLoading = false;
      });
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('TestClosed')) {
        setState(() {
          errorMessage = 'Тест закрыт';
          isLoading = false;
        });
      } else if (errorStr.contains('TestAlreadyTaken')) {
        setState(() {
          errorMessage = 'Тест уже пройден';
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Ошибка загрузки: $errorStr';
          isLoading = false;
        });
      }
    }
  }

  void startTest() {
    setState(() {
      testStarted = true;
    });
  }

  Future<void> submitTest() async {
    if (answers.length < test!.questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, ответьте на все вопросы'),
        ),
      );
      return;
    }

    try {
      final apiService = ApiService();
      final result = await apiService.submitTest(widget.testId, answers);
      
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TestResultScreen(
              testTitle: test!.title,
              score: result['score'] ?? 0,
              maxScore: result['max'] ?? test!.questions.length,
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка отправки: ${e.toString()}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(test?.title ?? 'Тест'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 18),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Назад'),
                      ),
                    ],
                  ),
                )
              : test == null
                  ? const Center(child: Text('Тест не найден'))
                  : !testStarted
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                test!.title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Количество вопросов:',
                                style: TextStyle(fontSize: 18),
                              ),
                              Text(
                                '${test!.questions.length}',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 40),
                              ElevatedButton(
                                onPressed: startTest,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 16,
                                  ),
                                ),
                                child: const Text(
                                  'Начать тест',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                test!.title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Вопросы:',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ...test!.questions.asMap().entries.map((entry) {
                                final index = entry.key;
                                final question = entry.value;
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${index + 1}. ${question.text}',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ...question.options.map((option) {
                                          return RadioListTile<String>(
                                            title: Text(option),
                                            value: option,
                                            groupValue: answers[question.id],
                                            onChanged: (value) {
                                              setState(() {
                                                answers[question.id] = value!;
                                              });
                                            },
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: submitTest,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                  child: const Text(
                                    'Узнать результат',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
    );
  }
}

