import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CreateLessonScreen extends StatefulWidget {
  const CreateLessonScreen({super.key});

  @override
  State<CreateLessonScreen> createState() => _CreateLessonScreenState();
}

class _CreateLessonScreenState extends State<CreateLessonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  List<dynamic> groups = [];
  List<int> selectedGroupIds = [];
  bool _isLoading = false;
  bool _loadingGroups = true;

  @override
  void initState() {
    super.initState();
    loadGroups();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> loadGroups() async {
    try {
      final apiService = ApiService();
      final loadedGroups = await apiService.getLecturerGroups();
      setState(() {
        groups = loadedGroups;
        _loadingGroups = false;
      });
    } catch (e) {
      setState(() {
        _loadingGroups = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки групп: ${e.toString()}')),
        );
      });
    }
  }

  Future<void> _createLesson() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedGroupIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы одну группу')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = ApiService();
      await apiService.createLesson(_nameCtrl.text, selectedGroupIds);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Урок создан')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Создать урок')),
      body: _loadingGroups
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Название урока',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? 'Введите название' : null,
                    ),
                    const SizedBox(height: 24),
                    const Text('Выберите группы:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    groups.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text(
                              'Группы не найдены. Обратитесь к администратору для создания групп.',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : Expanded(
                            child: ListView.builder(
                              itemCount: groups.length,
                              itemBuilder: (context, index) {
                                final group = groups[index];
                                final isSelected = selectedGroupIds.contains(group['id']);
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  child: CheckboxListTile(
                                    title: Text(group['name']),
                                    value: isSelected,
                                    onChanged: (value) {
                                      setState(() {
                                        if (value == true) {
                                          selectedGroupIds.add(group['id']);
                                        } else {
                                          selectedGroupIds.remove(group['id']);
                                        }
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                    if (groups.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _createLesson,
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Создать', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

