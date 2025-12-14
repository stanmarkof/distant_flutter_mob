import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/feedback.dart' as models;

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController();
  bool _isLoading = false;
  bool _loadingProfile = true;
  String? _error;
  String? _success;
  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final apiService = ApiService();
      final profile = await apiService.getProfile();
      setState(() {
        _userProfile = profile;
        _loadingProfile = false;
      });
    } catch (e) {
      setState(() {
        _loadingProfile = false;
        _error = 'Ошибка загрузки профиля: ${e.toString()}';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_userProfile == null) {
      setState(() => _error = 'Профиль не загружен');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });

    try {
      // Формируем ФИО
      final fullName = [
        _userProfile!['lastName'],
        _userProfile!['firstName'],
        _userProfile!['middleName'],
      ].where((e) => e != null && e.toString().isNotEmpty).join(' ');

      final feedback = models.Feedback(
        userName: fullName.isNotEmpty ? fullName : _userProfile!['userName'] ?? '',
        email: _userProfile!['email'] ?? '',
        message: _messageCtrl.text,
      );

      final apiService = ApiService();
      final success = await apiService.submitFeedback(feedback);

      setState(() {
        _isLoading = false;
        if (success) {
          _success = 'Отзыв успешно отправлен';
          _messageCtrl.clear();
        } else {
          _error = 'Ошибка отправки отзыва';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Ошибка: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Оставить отзыв')),
      body: _loadingProfile
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Оставьте свой отзыв',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    if (_userProfile != null) ...[
                      Card(
                        color: Colors.grey[100],
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'От: ${[
                                  _userProfile!['lastName'],
                                  _userProfile!['firstName'],
                                  _userProfile!['middleName'],
                                ].where((e) => e != null && e.toString().isNotEmpty).join(' ').isNotEmpty ? [
                                  _userProfile!['lastName'],
                                  _userProfile!['firstName'],
                                  _userProfile!['middleName'],
                                ].where((e) => e != null && e.toString().isNotEmpty).join(' ') : _userProfile!['userName']}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text('Email: ${_userProfile!['email']}'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    TextFormField(
                      controller: _messageCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Сообщение',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 5,
                      validator: (v) => v!.isEmpty ? 'Введите сообщение' : null,
                    ),
              const SizedBox(height: 24),
              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              if (_success != null)
                Text(
                  _success!,
                  style: const TextStyle(color: Colors.green, fontSize: 16),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Отправить', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

