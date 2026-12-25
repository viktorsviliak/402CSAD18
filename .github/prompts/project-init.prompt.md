---
description: "Оркестратор: від порожнього репозиторію до перевіреного проєкту"
agent: build-engineer
---
# /project-init

**Передумови:** Git, Node.js 22.12+, доступ до registry.npmjs.org.

**Дії.** Виконай строго по порядку, читаючи кожен файл:
1. [git-init](git-init.prompt.md)
2. [create-project](create-project.prompt.md)
3. [create-build](create-build.prompt.md)
4. [create-actions](create-actions.prompt.md)
5. [check](check.prompt.md)

Після кожного кроку виконай його розділ «Перевірка». Передавай далі список
створених файлів.

**Помилка:** якщо крок не пройшов перевірку, зупинись. Не запускай наступні
кроки. Виведи назву кроку, причину і спосіб виправлення.

**Результат:** таблиця «крок, статус, файли». Успіх оголошуй лише після
`STATUS: PASSED` від `/check`.

**Повторний запуск:** не змінює коректні файли, `git status` лишається чистим.
