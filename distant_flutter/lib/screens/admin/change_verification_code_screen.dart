import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ChangeVerificationCodeScreen extends StatefulWidget {
  const ChangeVerificationCodeScreen({super.key});

  @override
  State<ChangeVerificationCodeScreen> createState() => _ChangeVerificationCodeScreenState();
}

class _ChangeVerificationCodeScreenState extends State<ChangeVerificationCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newCodeCtrl = TextEditingController();
  final _confirmCodeCtrl = TextEditingController();
  bool _isLoading = false;
  String? _currentCode;
  bool _loadingCurrent = true;

  @override
  void initState() {
    super.initState();
    loadCurrentCode();
  }

  @override
  void dispose() {
    _newCodeCtrl.dispose();
    _confirmCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> loadCurrentCode() async {
    try {
      final apiService = ApiService();
      final code = await apiService.getVerificationCode();
      setState(() {
        _currentCode = code;
        _loadingCurrent = false;
      });
    } catch (e) {
      setState(() => _loadingCurrent = false);
    }
  }

  Future<void> _changeCode() async {
    if (!_formKey.currentState!.validate()) return;

    if (_newCodeCtrl.text != _confirmCodeCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Коды не совпадают')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = ApiService();
      await apiService.changeVerificationCode(_newCodeCtrl.text, _confirmCodeCtrl.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Код изменен')),
        );
        loadCurrentCode();
        _newCodeCtrl.clear();
        _confirmCodeCtrl.clear();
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
      appBar: AppBar(title: const Text('Изменить код регистрации')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _loadingCurrent
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Текущий код: ${_currentCode ?? 'Не загружен'}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _newCodeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Новый код',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? 'Введите новый код' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmCodeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Подтвердите новый код',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? 'Подтвердите код' : null,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _changeCode,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Изменить код', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

