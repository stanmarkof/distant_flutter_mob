import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'add_question_screen.dart';
import 'test_results_screen.dart';

class LecturerTestPageScreen extends StatefulWidget {
  final int testId;

  const LecturerTestPageScreen({super.key, required this.testId});

  @override
  State<LecturerTestPageScreen> createState() => _LecturerTestPageScreenState();
}

class _LecturerTestPageScreenState extends State<LecturerTestPageScreen> {
  Map<String, dynamic>? test;
  bool isLoading = true;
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
      final loadedTest = await apiService.getLecturerTest(widget.testId);
      setState(() {
        test = loadedTest;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка загрузки: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Future<void> _toggleTestStatus() async {
    try {
      final apiService = ApiService();
      if (test!['isOpen']) {
        await apiService.closeTest(widget.testId);
      } else {
        await apiService.openTest(widget.testId);
      }
      loadTest();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(test?['title'] ?? 'Тест')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : test == null
                  ? const Center(child: Text('Тест не найден'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            test!['title'],
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          const Text('Вопросы:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...((test!['questions'] as List?) ?? []).map((q) => Card(
                            child: ListTile(
                              title: Text(q['text']),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Варианты: ${q['options']}'),
                                  Text('Правильный ответ: ${q['correctAnswer']}'),
                                ],
                              ),
                            ),
                          )),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddQuestionScreen(testId: widget.testId),
                                ),
                              );
                              loadTest();
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Добавить вопрос'),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TestResultsScreen(testId: widget.testId),
                                ),
                              );
                            },
                            icon: const Icon(Icons.assessment),
                            label: const Text('Посмотреть результаты'),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _toggleTestStatus,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: test!['isOpen'] ? Colors.red : Colors.green,
                            ),
                            child: Text(
                              test!['isOpen'] ? 'Закрыть тест' : 'Открыть тест',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}

