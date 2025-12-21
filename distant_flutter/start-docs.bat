@echo off
echo Запуск документации docsify...
echo.
echo Убедитесь, что вы находитесь в корне проекта!
echo Текущая директория: %CD%
echo.
cd /d "%~dp0"
echo Переход в: %CD%
echo.
echo Запуск docsify serve docs...
echo.
docsify serve docs
pause

