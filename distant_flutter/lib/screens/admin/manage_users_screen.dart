import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  List<dynamic> users = [];
  List<dynamic> groups = [];
  bool isLoading = true;
  String? errorMessage;
  final _searchUserIdCtrl = TextEditingController();
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    _searchUserIdCtrl.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedUsers = await apiService.getUsers();
      final loadedGroups = await apiService.getGroups();
      setState(() {
        users = loadedUsers;
        groups = loadedGroups;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка загрузки: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Future<void> _changeRole(int userId, String newRole, int? groupId) async {
    try {
      final apiService = ApiService();
      await apiService.changeUserRole(userId, newRole, groupId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Роль изменена')),
      );
      loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: ${e.toString()}')),
      );
    }
  }

  Future<void> _deleteUser(int userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: const Text('Вы уверены, что хотите удалить этого пользователя?'),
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
        await apiService.deleteUser(userId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Пользователь удален')),
        );
        loadData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: ${e.toString()}')),
        );
      }
    }
  }

  List<dynamic> get filteredUsers {
    var filtered = users;
    if (_searchUserIdCtrl.text.isNotEmpty) {
      filtered = filtered.where((u) => u['id'].toString().contains(_searchUserIdCtrl.text)).toList();
    }
    if (_selectedRole != null && _selectedRole!.isNotEmpty) {
      filtered = filtered.where((u) => u['role'] == _selectedRole).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Управление пользователями')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchUserIdCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Поиск по ID',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _selectedRole,
                            decoration: const InputDecoration(
                              labelText: 'Фильтр по роли',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem(value: '', child: Text('Все роли')),
                              const DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                              const DropdownMenuItem(value: 'Lecturer', child: Text('Lecturer')),
                              const DropdownMenuItem(value: 'Student', child: Text('Student')),
                            ],
                            onChanged: (value) => setState(() => _selectedRole = value),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              title: Text(user['userName'] ?? ''),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('ID: ${user['id']}'),
                                  Text('Email: ${user['email'] ?? ''}'),
                                  Text('Роль: ${user['role'] ?? ''}'),
                                  if (user['groupName'] != null) Text('Группа: ${user['groupName']}'),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    child: const Text('Изменить роль'),
                                    onTap: () {
                                      Future.delayed(Duration.zero, () {
                                        _showChangeRoleDialog(user);
                                      });
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Text('Удалить'),
                                    onTap: () => _deleteUser(user['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  void _showChangeRoleDialog(dynamic user) {
    String selectedRole = user['role'] ?? '';
    int? selectedGroupId;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Изменить роль'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: 'Роль'),
                items: const [
                  DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                  DropdownMenuItem(value: 'Lecturer', child: Text('Lecturer')),
                  DropdownMenuItem(value: 'Student', child: Text('Student')),
                ],
                onChanged: (value) => setState(() => selectedRole = value ?? ''),
              ),
              if (selectedRole == 'Student')
                DropdownButtonFormField<int>(
                  value: selectedGroupId,
                  decoration: const InputDecoration(labelText: 'Группа'),
                  items: groups.map<DropdownMenuItem<int>>((g) => DropdownMenuItem(
                    value: g['id'] as int,
                    child: Text(g['name']),
                  )).toList(),
                  onChanged: (value) => setState(() => selectedGroupId = value),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                _changeRole(user['id'], selectedRole, selectedGroupId);
                Navigator.pop(context);
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}

