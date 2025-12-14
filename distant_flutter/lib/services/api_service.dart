import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lesson.dart';
import '../models/material.dart';
import '../models/test.dart';
import '../models/test_result.dart';
import '../models/feedback.dart';

class ApiService {
  
  static const String baseUrl = 'http://localhost:5000/api';

  // Получить сохранённый токен
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // Логин
  Future<bool> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userName': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final token = jsonDecode(response.body)['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      return true;
    }
    return false;
  }

  // Регистрация
  Future<Map<String, dynamic>> register({
    required String lastName,
    required String firstName,
    required String middleName,
    required String email,
    required String userName,
    required String password,
    required String confirmPassword,
    required String verificationCode,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'lastName': lastName,
        'firstName': firstName,
        'middleName': middleName,
        'email': email,
        'userName': userName,
        'password': password,
        'confirmPassword': confirmPassword,
        'verificationCode': verificationCode,
      }),
    );

    if (response.statusCode == 200) {
      final token = jsonDecode(response.body)['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      return {'success': true, 'token': token};
    } else {
      final body = jsonDecode(response.body);
      return {'success': false, 'error': body['title'] ?? body.toString()};
    }
  }

  // Выход
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  // GET запрос с токеном
  Future<http.Response> get(String endpoint) async {
    final token = await getToken();
    return http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  // Вспомогательный метод для декодирования JSON
  dynamic jsonDecode(String source) {
    return json.decode(source);
  }

  // POST запрос с токеном
  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    final token = await getToken();
    return http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
  }

  // Получить список уроков для студента
  Future<List<Lesson>> getLessons() async {
    final response = await get('/student/lessons');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Lesson.fromJson(json)).toList();
    }
    throw Exception('Failed to load lessons: ${response.statusCode}');
  }

  // Получить детали урока
  Future<Lesson> getLesson(int id) async {
    final response = await get('/student/lesson/$id');
    if (response.statusCode == 200) {
      return Lesson.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load lesson: ${response.statusCode}');
  }

  // Получить материал
  Future<Material> getMaterial(int id) async {
    final response = await get('/student/material/$id');
    if (response.statusCode == 200) {
      return Material.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load material: ${response.statusCode}');
  }

  // Получить тест с вопросами
  Future<Test> getTest(int id) async {
    final response = await get('/student/test/$id');
    if (response.statusCode == 200) {
      return Test.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 400) {
      final body = jsonDecode(response.body);
      if (body['error'] == 'TestClosed') {
        throw Exception('TestClosed');
      } else if (body['error'] == 'TestAlreadyTaken') {
        throw Exception('TestAlreadyTaken');
      }
    }
    throw Exception('Failed to load test: ${response.statusCode}');
  }

  // Отправить ответы на тест
  Future<Map<String, dynamic>> submitTest(int testId, Map<int, String> answers) async {
    final response = await post(
      '/student/test/$testId/submit',
      answers.map((key, value) => MapEntry(key.toString(), value)),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to submit test: ${response.statusCode}');
  }

  // Получить результаты тестов
  Future<List<TestResult>> getResults() async {
    final response = await get('/student/results');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => TestResult.fromJson(json)).toList();
    }
    throw Exception('Failed to load results: ${response.statusCode}');
  }

  // Отправить отзыв
  Future<bool> submitFeedback(Feedback feedback) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Токен авторизации не найден');
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/feedback'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(feedback.toJson()),
      );
      
      if (response.statusCode == 200) {
        return true;
      } else {
        final errorBody = response.body;
        throw Exception('Ошибка отправки отзыва (${response.statusCode}): $errorBody');
      }
    } catch (e) {
      throw Exception('Ошибка отправки отзыва: ${e.toString()}');
    }
  }

  // Получить профиль текущего пользователя
  Future<Map<String, dynamic>> getProfile() async {
    final response = await get('/auth/profile');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load profile: ${response.statusCode}');
  }

  // Обновить профиль текущего пользователя
  Future<bool> updateProfile(String userName, String email, String firstName, String lastName, String middleName) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await getToken()}',
      },
      body: jsonEncode({
        'userName': userName,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'middleName': middleName,
      }),
    );
    return response.statusCode == 200;
  }

  // === ADMIN METHODS ===
  
  // Получить список пользователей
  Future<List<dynamic>> getUsers() async {
    final response = await get('/internal/admin/users');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load users: ${response.statusCode}');
  }

  // Получить список групп
  Future<List<dynamic>> getGroups() async {
    final response = await get('/internal/admin/groups');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load groups: ${response.statusCode}');
  }

  // Создать группу
  Future<bool> createGroup(String name) async {
    final response = await post('/internal/admin/group', {'name': name});
    return response.statusCode == 200;
  }

  // Изменить роль пользователя
  Future<bool> changeUserRole(int userId, String newRole, int? groupId) async {
    final response = await post('/internal/admin/user/$userId/role', {
      'newRole': newRole,
      'groupId': groupId,
    });
    return response.statusCode == 200;
  }

  // Удалить пользователя
  Future<bool> deleteUser(int userId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/internal/admin/user/$userId'),
      headers: {
        'Authorization': 'Bearer ${await getToken()}',
      },
    );
    return response.statusCode == 200;
  }

  // Получить код верификации
  Future<String> getVerificationCode() async {
    final response = await get('/internal/admin/verification-code');
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['currentVerificationCode'] ?? body['CurrentVerificationCode'] ?? '';
    }
    throw Exception('Failed to load verification code');
  }

  // Изменить код верификации
  Future<bool> changeVerificationCode(String newCode, String confirmCode) async {
    final response = await post('/internal/admin/verification-code', {
      'newVerificationCode': newCode,
      'confirmNewVerificationCode': confirmCode,
    });
    return response.statusCode == 200;
  }

  // Получить все отзывы
  Future<List<Feedback>> getAllFeedbacks() async {
    try {
      final response = await get('/internal/admin/feedbacks');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Feedback.fromJson(json)).toList();
      } else {
        final errorBody = response.body;
        throw Exception('Ошибка загрузки отзывов (${response.statusCode}): $errorBody');
      }
    } catch (e) {
      throw Exception('Ошибка загрузки отзывов: ${e.toString()}');
    }
  }

  // Удалить отзыв
  Future<bool> deleteFeedback(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/internal/admin/feedback/$id'),
      headers: {
        'Authorization': 'Bearer ${await getToken()}',
      },
    );
    return response.statusCode == 200;
  }

  // === LECTURER METHODS ===

  // Получить список групп (для лектора)
  Future<List<dynamic>> getLecturerGroups() async {
    final response = await get('/internal/lecturer/groups');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load groups: ${response.statusCode}');
  }

  // Получить уроки лектора
  Future<List<dynamic>> getLecturerLessons() async {
    final response = await get('/internal/lecturer/lessons');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load lessons: ${response.statusCode}');
  }

  // Получить детали урока лектора
  Future<Map<String, dynamic>> getLecturerLesson(int id) async {
    final response = await get('/internal/lecturer/lesson/$id');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load lesson: ${response.statusCode}');
  }

  // Создать урок
  Future<Map<String, dynamic>> createLesson(String name, List<int> groupIds) async {
    final response = await post('/internal/lecturer/lesson', {
      'name': name,
      'groupIds': groupIds,
    });
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create lesson: ${response.statusCode}');
  }

  // Обновить урок
  Future<bool> updateLesson(int id, String name, List<int> groupIds) async {
    final response = await http.put(
      Uri.parse('$baseUrl/internal/lecturer/lesson/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await getToken()}',
      },
      body: jsonEncode({
        'name': name,
        'groupIds': groupIds,
      }),
    );
    return response.statusCode == 200;
  }

  // Удалить урок
  Future<bool> deleteLesson(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/internal/lecturer/lesson/$id'),
      headers: {
        'Authorization': 'Bearer ${await getToken()}',
      },
    );
    return response.statusCode == 200;
  }

  // Создать материал
  Future<Map<String, dynamic>> createMaterial(int lessonId, String title, String content) async {
    final response = await post('/internal/lecturer/material', {
      'lessonId': lessonId,
      'title': title,
      'content': content,
    });
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create material: ${response.statusCode}');
  }

  // Обновить материал
  Future<bool> updateMaterial(int id, String title, String content) async {
    final response = await http.put(
      Uri.parse('$baseUrl/internal/lecturer/material/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await getToken()}',
      },
      body: jsonEncode({
        'title': title,
        'content': content,
      }),
    );
    return response.statusCode == 200;
  }

  // Удалить материал
  Future<bool> deleteMaterial(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/internal/lecturer/material/$id'),
      headers: {
        'Authorization': 'Bearer ${await getToken()}',
      },
    );
    return response.statusCode == 200;
  }

  // Создать тест
  Future<Map<String, dynamic>> createTest(String title, int lessonId) async {
    final response = await post('/internal/lecturer/test', {
      'title': title,
      'lessonId': lessonId,
    });
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create test: ${response.statusCode}');
  }

  // Получить тест лектора
  Future<Map<String, dynamic>> getLecturerTest(int id) async {
    final response = await get('/internal/lecturer/test/$id');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load test: ${response.statusCode}');
  }

  // Добавить вопрос
  Future<Map<String, dynamic>> addQuestion(int testId, String text, List<String> options, String correctAnswer) async {
    final response = await post('/internal/lecturer/test/$testId/question', {
      'text': text,
      'options': options,
      'correctAnswer': correctAnswer,
    });
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to add question: ${response.statusCode}');
  }

  // Открыть тест
  Future<bool> openTest(int id) async {
    final response = await post('/internal/lecturer/test/$id/open', {});
    return response.statusCode == 200;
  }

  // Закрыть тест
  Future<bool> closeTest(int id) async {
    final response = await post('/internal/lecturer/test/$id/close', {});
    return response.statusCode == 200;
  }

  // Получить результаты теста
  Future<Map<String, dynamic>> getTestResults(int testId) async {
    final response = await get('/internal/lecturer/test/$testId/results');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load test results: ${response.statusCode}');
  }
}