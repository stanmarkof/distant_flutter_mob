import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../services/api_service.dart';
import '../screens/login_screen.dart';
import '../screens/student/available_lessons_screen.dart';
import '../screens/student/my_results_screen.dart';
import '../screens/account/profile_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/lecturer/lecturer_home_screen.dart';
import '../screens/documentation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? userRole;
  Map<String, dynamic>? userProfile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final apiService = ApiService();
      final token = await apiService.getToken();
      if (token != null) {
        final decodedToken = JwtDecoder.decode(token);
        final roles = decodedToken['role'] ?? decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];
        final role = roles is List ? roles.first : roles?.toString();
        
        // Загружаем профиль для получения ФИО
        try {
          final profile = await apiService.getProfile();
          setState(() {
            userRole = role;
            userProfile = profile;
            isLoading = false;
          });
        } catch (e) {
          setState(() {
            userRole = role;
            isLoading = false;
          });
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Widget _getAppBarTitle() {
    if (userProfile == null) {
      return const Text('Дистанционное обучение');
    }
    
    final lastName = userProfile!['lastName'] ?? '';
    final firstName = userProfile!['firstName'] ?? '';
    final middleName = userProfile!['middleName'] ?? '';
    final role = userProfile!['role'] ?? '';
    
    final fullName = [
      lastName,
      firstName,
      middleName,
    ].where((e) => e != null && e.toString().isNotEmpty).join(' ');
    
    final displayName = fullName.isEmpty 
        ? userProfile!['userName'] ?? ''
        : fullName;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayName,
          style: const TextStyle(fontSize: 14),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (role.isNotEmpty)
          Text(
            role,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Определяем интерфейс в зависимости от роли
    if (userRole == 'Admin') {
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: _getAppBarTitle(),
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DocumentationScreen(),
                    ),
                  );
                },
                tooltip: 'Документация',
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await ApiService().logout();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.admin_panel_settings), text: 'Администрирование'),
                Tab(icon: Icon(Icons.person), text: 'Профиль'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              const AdminHomeScreen(),
              ProfileScreen(onProfileUpdated: loadUserData),
            ],
          ),
        ),
      );
    } else if (userRole == 'Lecturer') {
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: _getAppBarTitle(),
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DocumentationScreen(),
                    ),
                  );
                },
                tooltip: 'Документация',
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await ApiService().logout();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.school), text: 'Мои уроки'),
                Tab(icon: Icon(Icons.person), text: 'Профиль'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              const LecturerHomeScreen(),
              ProfileScreen(onProfileUpdated: loadUserData),
            ],
          ),
        ),
      );
    } else {
      // Student
      return DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: _getAppBarTitle(),
            actions: [
              IconButton(
                icon: const Icon(Icons.help_outline),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DocumentationScreen(),
                    ),
                  );
                },
                tooltip: 'Документация',
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await ApiService().logout();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.book), text: 'Уроки'),
                Tab(icon: Icon(Icons.assessment), text: 'Результаты'),
                Tab(icon: Icon(Icons.person), text: 'Профиль'),
                Tab(icon: Icon(Icons.feedback), text: 'Отзыв'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              const AvailableLessonsScreen(),
              const MyResultsScreen(),
              ProfileScreen(onProfileUpdated: loadUserData),
              const FeedbackScreen(),
            ],
          ),
        ),
      );
    }
  }
}