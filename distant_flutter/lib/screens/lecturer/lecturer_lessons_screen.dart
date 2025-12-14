import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'create_lesson_screen.dart';
import 'lecturer_lesson_page_screen.dart';

class LecturerLessonsScreen extends StatefulWidget {
  const LecturerLessonsScreen({super.key});

  @override
  State<LecturerLessonsScreen> createState() => _LecturerLessonsScreenState();
}

class _LecturerLessonsScreenState extends State<LecturerLessonsScreen> {
  List<dynamic> lessons = [];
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
      final loadedLessons = await apiService.getLecturerLessons();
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

  Future<void> _deleteLesson(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: const Text('Вы уверены, что хотите удалить этот урок?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final apiService = ApiService();
        await apiService.deleteLesson(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Урок удален')),
        );
        loadLessons();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои уроки'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateLessonScreen()),
              );
              loadLessons();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : lessons.isEmpty
                  ? const Center(child: Text('Уроков пока нет'))
                  : RefreshIndicator(
                      onRefresh: loadLessons,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: lessons.length,
                        itemBuilder: (context, index) {
                          final lesson = lessons[index];
                          final groups = (lesson['groups'] as List?)?.map((g) => g['name']).join(', ') ?? '';
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              title: Text(lesson['name'] ?? ''),
                              subtitle: Text('Группы: $groups'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteLesson(lesson['id']),
                                  ),
                                  const Icon(Icons.arrow_forward),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LecturerLessonPageScreen(lessonId: lesson['id']),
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

