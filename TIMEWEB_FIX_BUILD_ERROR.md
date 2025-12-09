# 🔧 Исправление ошибки "npm run build" в Timeweb

## ❌ Проблема

```
ERROR: process "/bin/sh -c npm run build" did not complete successfully: exit code: 1
npm error Missing script: "build"
```

## ✅ Решение

### Шаг 1: Обновите Dockerfile в GitHub

1. Закоммитьте текущий `Dockerfile` в GitHub
2. Убедитесь, что в Dockerfile **НЕТ** строки `RUN npm run build`
3. В Dockerfile должно быть только `CMD ["npm", "start"]`

### Шаг 2: Настройте панель Timeweb

Зайдите в панель Timeweb → **Настройки деплоя**:

#### ❌ НЕПРАВИЛЬНО:
```
Команда сборки: npm run build
Команда запуска: docker run -d --name kie-bot --env-file .env kie-bot
```

#### ✅ ПРАВИЛЬНО:
```
Команда сборки: (ОСТАВЬТЕ ПУСТЫМ)
Команда запуска: (ОСТАВЬТЕ ПУСТЫМ)
```

**Почему пусто?**
- Timeweb автоматически использует `Dockerfile`
- Dockerfile уже содержит `CMD ["npm", "start"]`
- Дополнительные команды не нужны!

### Шаг 3: Проверьте настройки окружения

В панели Timeweb → **Окружение**:
- **Окружение:** `Node.js`
- **Фреймворк:** `Nest` (или любой другой)
- **Версия:** `24` (или последняя доступная)

### Шаг 4: Пересоберите проект

1. В панели Timeweb нажмите **"Пересобрать"** или **"Redeploy"**
2. Дождитесь завершения сборки
3. Проверьте логи - ошибки быть не должно

## 📋 Текущий Dockerfile (правильный)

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

# Create symlink for python command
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

# Set environment variables
ENV NODE_ENV=production

# NOTE: No build step needed - this is a Python bot wrapped in Node.js
# The bot runs directly via "npm start" which executes index.js -> run_bot.py

# Start the bot
CMD ["npm", "start"]
```

## ⚠️ Важно

- **НЕ добавляйте** команду `npm run build` в Dockerfile
- **НЕ указывайте** команду сборки в панели Timeweb
- **НЕ указывайте** команду запуска в панели Timeweb (если используете Dockerfile)
- Dockerfile уже содержит всё необходимое!

## 🔍 Проверка

После исправления в логах должно быть:
```
✅ Build successful
✅ Starting bot with: npm start
✅ Bot is running
```

Вместо:
```
❌ npm error Missing script: "build"
```

---

**Если проблема осталась:**
1. Убедитесь, что Dockerfile обновлён в GitHub
2. Проверьте, что в панели Timeweb команды сборки и запуска ПУСТЫЕ
3. Пересоберите проект заново

