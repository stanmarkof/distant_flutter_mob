# Как правильно запустить документацию

## Правильная команда запуска

**ВАЖНО:** Запускайте команду из корня проекта, а НЕ из папки `.docs`!

### Шаг 1: Перейдите в корень проекта

```bash
cd C:\trmp\kursach\distant_flutter
```

### Шаг 2: Запустите docsify

```bash
docsify serve docs
```

**НЕПРАВИЛЬНО:**
```bash
cd C:\trmp\kursach\distant_flutter\.docs  # ❌ Неправильно!
docsify serve docs  # ❌ Это не сработает!
```

**ПРАВИЛЬНО:**
```bash
cd C:\trmp\kursach\distant_flutter  # ✅ Правильно!
docsify serve docs  # ✅ Это сработает!
```

## Если видите старую версию документации

1. **Остановите сервер docsify** (нажмите `Ctrl + C` в терминале)

2. **Очистите кэш браузера:**
   - Нажмите `Ctrl + Shift + Delete`
   - Или откройте браузер в режиме инкогнито (`Ctrl + Shift + N`)

3. **Запустите команду заново из правильной директории:**
   ```bash
   cd C:\trmp\kursach\distant_flutter
   docsify serve docs
   ```

4. **Откройте в браузере:** `http://localhost:3000`

## Проверка структуры

Убедитесь, что в папке `docs/` есть следующие файлы:

- ✅ `index.html`
- ✅ `_sidebar.md`
- ✅ `README.md` (должен начинаться с "# Документация мобильного приложения")
- ✅ `features.md`
- ✅ `first-steps.md`
- ✅ `troubleshooting.md`
- ✅ `confidentiality.md`

**НЕ должно быть:**
- ❌ Папки `guide/`
- ❌ Файла `README_SERVE.md`
- ❌ Файла `DEPLOY.md`

## Если проблема сохраняется

1. Проверьте содержимое `docs/README.md` - он должен начинаться с "# Документация мобильного приложения"
2. Убедитесь, что вы запускаете команду из директории `C:\trmp\kursach\distant_flutter`
3. Попробуйте остановить все процессы docsify и запустить заново

