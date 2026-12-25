---
description: "Перевіряє репозиторій і доповнює .gitignore"
agent: build-engineer
---
# /git-init

**Передумови:** встановлено Git, відкрито корінь репозиторію.

**Дії**
1. `git rev-parse --is-inside-work-tree`. Якщо це не репозиторій, `git init`.
2. Створи `.gitignore` або додай до нього лише відсутні рядки:
   `node_modules/`, `dist/`, `build/`, `coverage/`, `*.log`, `.env`, `*.pem`,
   `*.key`, `.vscode/`.
3. Покажи `git status --short` і поточну гілку.

**Очікувані файли:** `.gitignore`.

**Перевірка:** `git check-ignore dist/hello.js node_modules/x` друкує обидва шляхи.

**Помилка:** `git не знайдено` або немає прав на запис: зупинись і повідом причину.

**Повторний запуск:** не додає дублікатів.
