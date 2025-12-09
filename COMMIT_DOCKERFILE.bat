@echo off
chcp 65001 >nul
echo.
echo ========================================
echo   КОММИТ ПРАВИЛЬНОГО DOCKERFILE
echo ========================================
echo.

cd /d "%~dp0"

echo [1/3] Проверка Git...
git --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Git не установлен!
    echo    Установите Git: https://git-scm.com/
    pause
    exit /b 1
)
echo ✅ Git найден

echo.
echo [2/3] Добавление Dockerfile в Git...
git add Dockerfile
if errorlevel 1 (
    echo ❌ Ошибка при добавлении файла
    pause
    exit /b 1
)
echo ✅ Dockerfile добавлен

echo.
echo [3/3] Коммит изменений...
git commit -m "Fix Dockerfile: remove npm run build, use node:24-slim"
if errorlevel 1 (
    echo ⚠️  Возможно, нет изменений для коммита
    echo    Или файл уже закоммичен
)

echo.
echo [4/4] Отправка в GitHub...
git push
if errorlevel 1 (
    echo ⚠️  Ошибка при отправке
    echo    Проверьте настройки Git (remote, credentials)
    pause
    exit /b 1
)

echo.
echo ========================================
echo   ✅ ГОТОВО!
echo ========================================
echo.
echo Теперь:
echo 1. Проверьте Dockerfile в GitHub
echo 2. В панели Timeweb убедитесь, что команды ПУСТЫЕ
echo 3. Пересоберите проект в Timeweb
echo.
pause

