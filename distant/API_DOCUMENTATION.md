# API Документация

## Базовый URL
```
http://localhost:5000/api
```

## Аутентификация

Все запросы (кроме логина и регистрации) требуют JWT токен в заголовке:
```
Authorization: Bearer <token>
```

## Публичные API (Public)

### Авторизация

#### POST /api/auth/login
Вход в систему

**Тело запроса:**
```json
{
  "userName": "string",
  "password": "string"
}
```

**Ответ:**
```json
{
  "token": "string"
}
```

#### POST /api/auth/register
Регистрация нового пользователя

**Тело запроса:**
```json
{
  "lastName": "string",
  "firstName": "string",
  "middleName": "string",
  "email": "string",
  "userName": "string",
  "password": "string",
  "confirmPassword": "string",
  "verificationCode": "string"
}
```

**Ответ:**
```json
{
  "token": "string"
}
```

#### GET /api/auth/profile
Получение профиля текущего пользователя

**Требует авторизации:** Да

**Ответ:**
```json
{
  "id": 0,
  "userName": "string",
  "email": "string",
  "firstName": "string",
  "lastName": "string",
  "middleName": "string",
  "role": "string",
  "groupName": "string"
}
```

#### PUT /api/auth/profile
Обновление профиля

**Требует авторизации:** Да

**Тело запроса:**
```json
{
  "userName": "string",
  "email": "string",
  "firstName": "string",
  "lastName": "string",
  "middleName": "string"
}
```

### Студенты

#### GET /api/student/lessons
Получение списка доступных уроков

**Требует авторизации:** Да (роль: Student)

**Ответ:**
```json
[
  {
    "id": 0,
    "name": "string",
    "lecturerName": "string",
    "materialsCount": 0,
    "testsCount": 0
  }
]
```

#### GET /api/student/lesson/{id}
Получение деталей урока

**Требует авторизации:** Да (роль: Student)

**Ответ:**
```json
{
  "id": 0,
  "name": "string",
  "lecturerName": "string",
  "materials": [...],
  "tests": [...]
}
```

#### GET /api/student/test/{id}
Получение теста

**Требует авторизации:** Да (роль: Student)

**Ответ:**
```json
{
  "id": 0,
  "title": "string",
  "questions": [
    {
      "id": 0,
      "text": "string",
      "options": ["string"]
    }
  ]
}
```

#### POST /api/student/test/{id}/submit
Отправка ответов на тест

**Требует авторизации:** Да (роль: Student)

**Тело запроса:**
```json
{
  "answers": {
    "questionId": "answer"
  }
}
```

**Ответ:**
```json
{
  "score": 0,
  "max": 0
}
```

### Отзывы

#### POST /api/feedback
Отправка отзыва

**Требует авторизации:** Да

**Тело запроса:**
```json
{
  "userName": "string",
  "email": "string",
  "message": "string"
}
```

## Внутренние API (Internal)

### Администраторы

#### GET /api/internal/admin/users
Получение списка всех пользователей

**Требует авторизации:** Да (роль: Admin)

#### GET /api/internal/admin/groups
Получение списка групп

**Требует авторизации:** Да (роль: Admin)

#### POST /api/internal/admin/group
Создание новой группы

**Требует авторизации:** Да (роль: Admin)

**Тело запроса:**
```json
{
  "name": "string"
}
```

#### GET /api/internal/admin/feedbacks
Получение всех отзывов

**Требует авторизации:** Да (роль: Admin)

#### DELETE /api/internal/admin/feedback/{id}
Удаление отзыва

**Требует авторизации:** Да (роль: Admin)

#### GET /api/internal/admin/statistics
Получение статистики действий пользователей

**Требует авторизации:** Да (роль: Admin)

**Параметры запроса:**
- `startDate` (опционально) - начальная дата
- `endDate` (опционально) - конечная дата
- `userId` (опционально) - ID пользователя

**Ответ:**
```json
{
  "totalActions": 0,
  "actionsByType": {
    "Login": 10,
    "SubmitTest": 5
  },
  "actionsByUser": [
    {
      "userId": 0,
      "userName": "string",
      "actionCount": 0
    }
  ],
  "recentActions": [...]
}
```

### Преподаватели

#### GET /api/internal/lecturer/groups
Получение списка групп

**Требует авторизации:** Да (роль: Lecturer)

#### GET /api/internal/lecturer/lessons
Получение уроков преподавателя

**Требует авторизации:** Да (роль: Lecturer)

#### POST /api/internal/lecturer/lesson
Создание урока

**Требует авторизации:** Да (роль: Lecturer)

**Тело запроса:**
```json
{
  "name": "string",
  "groupIds": [0]
}
```

#### POST /api/internal/lecturer/material
Создание материала

**Требует авторизации:** Да (роль: Lecturer)

**Тело запроса:**
```json
{
  "lessonId": 0,
  "title": "string",
  "content": "string"
}
```

#### POST /api/internal/lecturer/test
Создание теста

**Требует авторизации:** Да (роль: Lecturer)

**Тело запроса:**
```json
{
  "lessonId": 0,
  "title": "string"
}
```

## Статистика действий

Система автоматически логирует следующие действия:

- **Login** - вход в систему
- **Register** - регистрация
- **SubmitTest** - прохождение теста
- **SubmitFeedback** - отправка отзыва
- **CreateLesson** - создание урока
- **CreateMaterial** - создание материала
- **CreateTest** - создание теста
- **DeleteFeedback** - удаление отзыва
- **UpdateProfile** - обновление профиля

## Коды ошибок

- `200` - Успешно
- `400` - Неверный запрос
- `401` - Не авторизован
- `403` - Доступ запрещен
- `404` - Не найдено
- `500` - Внутренняя ошибка сервера

