import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/feedback.dart' as models;

class ViewFeedbacksScreen extends StatefulWidget {
  const ViewFeedbacksScreen({super.key});

  @override
  State<ViewFeedbacksScreen> createState() => _ViewFeedbacksScreenState();
}

class _ViewFeedbacksScreenState extends State<ViewFeedbacksScreen> {
  List<models.Feedback> feedbacks = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadFeedbacks();
  }

  Future<void> loadFeedbacks() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedFeedbacks = await apiService.getAllFeedbacks();
      setState(() {
        feedbacks = loadedFeedbacks;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка загрузки: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Future<void> _deleteFeedback(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: const Text('Вы уверены, что хотите удалить этот отзыв?'),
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
        await apiService.deleteFeedback(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Отзыв удален')),
        );
        loadFeedbacks();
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
      appBar: AppBar(title: const Text('Отзывы пользователей')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : feedbacks.isEmpty
                  ? const Center(child: Text('Отзывов пока нет'))
                  : RefreshIndicator(
                      onRefresh: loadFeedbacks,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: feedbacks.length,
                        itemBuilder: (context, index) {
                          final feedback = feedbacks[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              title: Text(feedback.userName),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Email: ${feedback.email}'),
                                  const SizedBox(height: 8),
                                  Text(feedback.message),
                                  if (feedback.dateSubmitted != null)
                                    Text(
                                      'Дата: ${feedback.dateSubmitted!.toString().substring(0, 16)}',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteFeedback(feedback.id!),
                              ),
                              isThreeLine: true,
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

