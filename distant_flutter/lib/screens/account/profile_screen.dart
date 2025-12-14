import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onProfileUpdated;
  
  const ProfileScreen({super.key, this.onProfileUpdated});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userInfo;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserInfo();
  }

  Future<void> loadUserInfo() async {
    try {
      final apiService = ApiService();
      final profile = await apiService.getProfile();
      setState(() {
        userInfo = profile;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки профиля: ${e.toString()}')),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Личный кабинет'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
              if (result == true) {
                loadUserInfo(); // Обновляем профиль после редактирования
                // Уведомляем родительский виджет об обновлении
                if (widget.onProfileUpdated != null) {
                  widget.onProfileUpdated!();
                }
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : userInfo == null
              ? const Center(child: Text('Не удалось загрузить информацию'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Информация о пользователе',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildInfoRow('Имя пользователя', userInfo!['userName'] ?? ''),
                      const SizedBox(height: 16),
                      _buildInfoRow('Email', userInfo!['email'] ?? ''),
                      const SizedBox(height: 16),
                      if (userInfo!['firstName'] != null)
                        _buildInfoRow('Имя', userInfo!['firstName']),
                      const SizedBox(height: 16),
                      if (userInfo!['lastName'] != null)
                        _buildInfoRow('Фамилия', userInfo!['lastName']),
                      const SizedBox(height: 16),
                      if (userInfo!['middleName'] != null && userInfo!['middleName'].toString().isNotEmpty)
                        _buildInfoRow('Отчество', userInfo!['middleName']),
                      const SizedBox(height: 16),
                      if (userInfo!['role'] != null)
                        _buildInfoRow('Роль', userInfo!['role']),
                      const SizedBox(height: 16),
                      if (userInfo!['role'] == 'Student' && userInfo!['groupName'] != null)
                        _buildInfoRow('Группа', userInfo!['groupName']),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

