import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/lesson.dart';
import 'lesson_page_screen.dart';

class AvailableLessonsScreen extends StatefulWidget {
  const AvailableLessonsScreen({super.key});

  @override
  State<AvailableLessonsScreen> createState() => _AvailableLessonsScreenState();
}

class _AvailableLessonsScreenState extends State<AvailableLessonsScreen> {
  List<Lesson> lessons = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadLessons();
  }

  Future<void> loadLessons() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedLessons = await apiService.getLessons();
      setState(() {
        lessons = loadedLessons;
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
        title: const Text('Доступные уроки'),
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
                        onPressed: loadLessons,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : lessons.isEmpty
                  ? const Center(
                      child: Text(
                        'Для вашей группы нет доступных уроков.',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadLessons,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: lessons.length,
                        itemBuilder: (context, index) {
                          final lesson = lessons[index];
                          return Card(
                            elevation: 4,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              title: Text(
                                lesson.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('Преподаватель: ${lesson.lecturerName ?? 'Не назначен'}'),
                                  Text('Материалов: ${lesson.materialsCount}'),
                                  Text('Тестов: ${lesson.testsCount}'),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LessonPageScreen(lessonId: lesson.id),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

