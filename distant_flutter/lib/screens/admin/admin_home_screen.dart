import 'package:flutter/material.dart';
import 'manage_users_screen.dart';
import 'create_group_screen.dart';
import 'change_verification_code_screen.dart';
import 'view_feedbacks_screen.dart';
import 'statistics_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Панель администратора')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMenuCard(
            context,
            'Управление пользователями',
            Icons.people,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ManageUsersScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            'Создать группу',
            Icons.group_add,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CreateGroupScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            'Настройка кода регистрации',
            Icons.vpn_key,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChangeVerificationCodeScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            'Просмотр обратной связи',
            Icons.feedback,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ViewFeedbacksScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildMenuCard(
            context,
            'Статистика действий',
            Icons.analytics,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const StatisticsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, size: 40),
        title: Text(title, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Icons.arrow_forward),
        onTap: onTap,
      ),
    );
  }
}

