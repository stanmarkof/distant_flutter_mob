import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../main.dart';

class VkAuthScreen extends StatefulWidget {
  const VkAuthScreen({super.key});

  @override
  State<VkAuthScreen> createState() => _VkAuthScreenState();
}

class _VkAuthScreenState extends State<VkAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _verificationCodeCtrl = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _verificationCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _authWithVk() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = ApiService();
      
      // Получаем URL для авторизации ВК
      final authUrlResponse = await apiService.getVkAuthUrl(_verificationCodeCtrl.text);
      
      if (authUrlResponse['success'] == true) {
        final authUrl = authUrlResponse['authUrl'];
        
        // Открываем браузер для авторизации ВК
        if (await canLaunchUrl(Uri.parse(authUrl))) {
          await launchUrl(
            Uri.parse(authUrl),
            mode: LaunchMode.externalApplication,
          );
          
          // После авторизации пользователь будет перенаправлен на redirect_uri
          // который обработает сервер и вернет токен
          // Здесь мы показываем сообщение пользователю
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Пожалуйста, завершите авторизацию в браузере'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        } else {
          setState(() {
            _error = 'Не удалось открыть браузер';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = authUrlResponse['error'] ?? 'Ошибка получения URL авторизации';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход через ВКонтакте')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_circle,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Авторизация через ВКонтакте',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _verificationCodeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Введите код, выданный дирекцией',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.vpn_key),
                ),
                validator: (v) => v!.isEmpty ? 'Введите код' : null,
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_error != null) const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _authWithVk,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.login),
                  label: Text(
                    _isLoading ? 'Загрузка...' : 'Войти через ВКонтакте',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Назад к входу'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

