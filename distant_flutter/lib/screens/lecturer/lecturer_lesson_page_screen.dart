import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'create_test_screen.dart';
import 'lecturer_test_page_screen.dart';
import 'add_material_screen.dart';

class LecturerLessonPageScreen extends StatefulWidget {
  final int lessonId;

  const LecturerLessonPageScreen({super.key, required this.lessonId});

  @override
  State<LecturerLessonPageScreen> createState() => _LecturerLessonPageScreenState();
}

class _LecturerLessonPageScreenState extends State<LecturerLessonPageScreen> {
  Map<String, dynamic>? lesson;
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
      final loadedLesson = await apiService.getLecturerLesson(widget.lessonId);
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
      appBar: AppBar(title: Text(lesson?['name'] ?? 'Урок')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : lesson == null
                  ? const Center(child: Text('Урок не найден'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson!['name'],
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          const Text('Группы с доступом:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...((lesson!['groups'] as List?) ?? []).map((g) => Text('• ${g['name']}')),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Материалы:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddMaterialScreen(lessonId: widget.lessonId),
                                    ),
                                  );
                                  loadLesson();
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Добавить'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...((lesson!['materials'] as List?) ?? []).map((m) => Card(
                            child: ListTile(
                              title: Text(m['title']),
                              onTap: () {
                                // TODO: Показать материал
                              },
                            ),
                          )),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Тесты:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CreateTestScreen(lessonId: widget.lessonId),
                                    ),
                                  );
                                  loadLesson();
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Создать'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...((lesson!['tests'] as List?) ?? []).map((t) => Card(
                            child: ListTile(
                              title: Text(t['title']),
                              subtitle: Text(t['isOpen'] ? 'Открыт' : 'Закрыт'),
                              trailing: const Icon(Icons.arrow_forward),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LecturerTestPageScreen(testId: t['id']),
                                  ),
                                );
                              },
                            ),
                          )),
                        ],
                      ),
                    ),
    );
  }
}

