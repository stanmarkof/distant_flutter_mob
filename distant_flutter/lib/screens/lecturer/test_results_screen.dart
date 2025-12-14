import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class TestResultsScreen extends StatefulWidget {
  final int testId;

  const TestResultsScreen({super.key, required this.testId});

  @override
  State<TestResultsScreen> createState() => _TestResultsScreenState();
}

class _TestResultsScreenState extends State<TestResultsScreen> {
  Map<String, dynamic>? results;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadResults();
  }

  Future<void> loadResults() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedResults = await apiService.getTestResults(widget.testId);
      setState(() {
        results = loadedResults;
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
      appBar: AppBar(title: Text('Результаты: ${results?['testTitle'] ?? ''}')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : results == null || (results!['results'] as List).isEmpty
                  ? const Center(child: Text('Результатов пока нет'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: (results!['results'] as List).length,
                      itemBuilder: (context, index) {
                        final result = results!['results'][index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            title: Text('${result['firstName']} ${result['lastName']}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ID: ${result['studentId']}'),
                                if (result['groupName'] != null) Text('Группа: ${result['groupName']}'),
                                Text('Результат: ${result['score']} из ${result['maxScore']}'),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

