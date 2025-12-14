import 'package:flutter/material.dart';
import 'dart:convert';
import '../../services/api_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, dynamic>? statistics;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final response = await apiService.get('/internal/admin/statistics');
      if (response.statusCode == 200) {
        setState(() {
          statistics = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Ошибка загрузки: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadStatistics,
          ),
        ],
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
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: loadStatistics,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : statistics == null
                  ? const Center(child: Text('Нет данных'))
                  : RefreshIndicator(
                      onRefresh: loadStatistics,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Общая статистика
                            _buildStatCard(
                              'Всего действий',
                              statistics!['totalActions']?.toString() ?? '0',
                              Icons.analytics,
                              Colors.blue,
                            ),
                            const SizedBox(height: 16),
                            
                            // Статистика по типам
                            if (statistics!['actionsByType'] != null)
                              _buildActionsByType(statistics!['actionsByType']),
                            const SizedBox(height: 16),
                            
                            // Топ пользователей
                            if (statistics!['actionsByUser'] != null)
                              _buildTopUsers(statistics!['actionsByUser']),
                            const SizedBox(height: 16),
                            
                            // Последние действия
                            if (statistics!['recentActions'] != null)
                              _buildRecentActions(statistics!['recentActions']),
                          ],
                        ),
                      ),
                    ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsByType(Map<String, dynamic> actionsByType) {
    final entries = actionsByType.entries.toList()
      ..sort((a, b) => (b.value as int).compareTo(a.value as int));

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Действия по типам',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...entries.map((entry) {
              final actionType = entry.key;
              final count = entry.value as int;
              final total = actionsByType.values
                  .map((v) => v as int)
                  .fold(0, (a, b) => a + b);
              final percentage = total > 0 ? (count / total * 100) : 0.0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _getActionTypeName(actionType),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          '$count (${percentage.toStringAsFixed(1)}%)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getActionTypeColor(actionType),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUsers(List<dynamic> actionsByUser) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Топ пользователей по активности',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...actionsByUser.asMap().entries.map((entry) {
              final index = entry.key;
              final user = entry.value;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(user['userName'] ?? 'Unknown'),
                trailing: Chip(
                  label: Text(
                    '${user['actionCount']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  backgroundColor: Colors.blue,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActions(List<dynamic> recentActions) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Последние действия',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...recentActions.take(20).map((action) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    _getActionTypeIcon(action['actionType']),
                    color: _getActionTypeColor(action['actionType']),
                  ),
                  title: Text(
                    _getActionTypeName(action['actionType']),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(action['description'] ?? ''),
                      const SizedBox(height: 4),
                      Text(
                        '${action['userName']} • ${_formatDateTime(action['timestamp'])}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _getActionTypeName(String actionType) {
    final names = {
      'Login': 'Вход в систему',
      'Register': 'Регистрация',
      'SubmitTest': 'Прохождение теста',
      'SubmitFeedback': 'Отправка отзыва',
      'DeleteFeedback': 'Удаление отзыва',
      'UpdateProfile': 'Обновление профиля',
      'CreateLesson': 'Создание урока',
      'CreateMaterial': 'Создание материала',
      'CreateTest': 'Создание теста',
    };
    return names[actionType] ?? actionType;
  }

  Color _getActionTypeColor(String actionType) {
    final colors = {
      'Login': Colors.green,
      'Register': Colors.blue,
      'SubmitTest': Colors.orange,
      'SubmitFeedback': Colors.purple,
      'DeleteFeedback': Colors.red,
      'UpdateProfile': Colors.teal,
      'CreateLesson': Colors.indigo,
      'CreateMaterial': Colors.cyan,
      'CreateTest': Colors.amber,
    };
    return colors[actionType] ?? Colors.grey;
  }

  IconData _getActionTypeIcon(String actionType) {
    final icons = {
      'Login': Icons.login,
      'Register': Icons.person_add,
      'SubmitTest': Icons.quiz,
      'SubmitFeedback': Icons.feedback,
      'DeleteFeedback': Icons.delete,
      'UpdateProfile': Icons.edit,
      'CreateLesson': Icons.book,
      'CreateMaterial': Icons.description,
      'CreateTest': Icons.assignment,
    };
    return icons[actionType] ?? Icons.info;
  }

  String _formatDateTime(dynamic timestamp) {
    if (timestamp == null) return '';
    try {
      final dateTime = DateTime.parse(timestamp.toString());
      return '${dateTime.day}.${dateTime.month}.${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return timestamp.toString();
    }
  }
}

