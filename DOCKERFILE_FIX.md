# 🔧 КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ DOCKERFILE

## ❌ ПРОБЛЕМА

В GitHub находится **НЕПРАВИЛЬНЫЙ Dockerfile**, который:
- Использует `FROM python:3.14-slim` (без Node.js)
- Пытается выполнить `npm ci`, но npm не установлен
- Устанавливает Flask и Gunicorn (не нужны для бота)

**Ошибка в логах:**
```
/bin/sh: 1: npm: not found
ERROR: process "/bin/sh -c npm ci" did not complete successfully
```

## ✅ РЕШЕНИЕ

### Шаг 1: Убедитесь, что правильный Dockerfile закоммичен

Текущий правильный Dockerfile должен быть таким:

```dockerfile
# Use Node.js 24 slim as base image
FROM node:24-slim

# Set working directory
WORKDIR /app

# Install system dependencies (Python 3 and pip for running Python bot)
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create symlink for python command (some scripts expect 'python' not 'python3')
RUN ln -s /usr/bin/python3 /usr/bin/python

# Copy package files first (for better caching)
COPY package*.json ./

# Install Node.js dependencies
RUN npm ci --only=production

# Copy Python requirements
COPY requirements.txt ./

# Install Python dependencies
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy all application files
COPY . .

# Set environment variables (can be overridden)
ENV NODE_ENV=production

# NOTE: No build step needed - this is a Python bot wrapped in Node.js
# The bot runs directly via "npm start" which executes index.js -> run_bot.py

# Start the bot
CMD ["npm", "start"]
```

### Шаг 2: Удалите старый неправильный Dockerfile из GitHub

Если в GitHub есть Dockerfile с `FROM python:3.14-slim`, его нужно:
1. Удалить или заменить на правильный
2. Закоммитить правильный Dockerfile

### Шаг 3: Проверьте настройки Timeweb

В панели Timeweb → **Настройки деплоя**:
- **Команда сборки:** ОСТАВЬТЕ ПУСТЫМ
- **Команда запуска:** ОСТАВЬТЕ ПУСТЫМ
- Timeweb автоматически использует Dockerfile из репозитория

### Шаг 4: Пересоберите проект

После обновления Dockerfile в GitHub:
1. Пересоберите проект в Timeweb
2. Проверьте логи - ошибки быть не должно

## 🔍 КАК ПРОВЕРИТЬ

Правильный Dockerfile должен:
- ✅ Начинаться с `FROM node:24-slim`
- ✅ Устанавливать Python 3 внутри Node.js образа
- ✅ Устанавливать зависимости через `npm ci`
- ✅ Запускать бота через `CMD ["npm", "start"]`
- ✅ НЕ содержать `FROM python:3.14-slim`
- ✅ НЕ устанавливать Flask/Gunicorn
- ✅ НЕ содержать `RUN npm run build`

## ⚠️ ВАЖНО

**НЕПРАВИЛЬНО:**
```dockerfile
FROM python:3.14-slim  # ❌ Нет Node.js!
RUN npm ci  # ❌ npm не установлен!
```

**ПРАВИЛЬНО:**
```dockerfile
FROM node:24-slim  # ✅ Есть Node.js
RUN apt-get install -y python3 python3-pip  # ✅ Устанавливаем Python
RUN npm ci  # ✅ npm уже есть в образе
```

---

**После исправления Dockerfile в GitHub, пересоберите проект в Timeweb!**

