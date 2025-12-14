import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/lesson.dart';
import 'material_page_screen.dart';
import 'test_page_screen.dart';

class LessonPageScreen extends StatefulWidget {
  final int lessonId;

  const LessonPageScreen({super.key, required this.lessonId});

  @override
  State<LessonPageScreen> createState() => _LessonPageScreenState();
}

class _LessonPageScreenState extends State<LessonPageScreen> {
  Lesson? lesson;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadLesson();
  }

  Future<void> loadLesson() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedLesson = await apiService.getLesson(widget.lessonId);
      setState(() {
        lesson = loadedLesson;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка загрузки: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson?.name ?? 'Урок'),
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
                        onPressed: loadLesson,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : lesson == null
                  ? const Center(child: Text('Урок не найден'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson!.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Материалы:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          lesson!.materials == null || lesson!.materials!.isEmpty
                              ? const Text('Материалы отсутствуют.')
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: lesson!.materials!.length,
                                  itemBuilder: (context, index) {
                                    final material = lesson!.materials![index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        title: Text(material.title),
                                        trailing: const Icon(Icons.arrow_forward),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => MaterialPageScreen(
                                                materialId: material.id,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                          const SizedBox(height: 24),
                          const Text(
                            'Тесты:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          lesson!.tests == null || lesson!.tests!.isEmpty
                              ? const Text('Тесты отсутствуют.')
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: lesson!.tests!.length,
                                  itemBuilder: (context, index) {
                                    final test = lesson!.tests![index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        title: Text(test.title),
                                        subtitle: Text(
                                          test.isOpen ? 'Открыт' : 'Закрыт',
                                          style: TextStyle(
                                            color: test.isOpen ? Colors.green : Colors.red,
                                          ),
                                        ),
                                        trailing: const Icon(Icons.arrow_forward),
                                        onTap: test.isOpen
                                            ? () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => TestPageScreen(
                                                      testId: test.id,
                                                    ),
                                                  ),
                                                );
                                              }
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
    );
  }
}

