---
description: "Створює GitHub Actions workflow для трьох ОС"
agent: build-engineer
---
# /create-actions

**Передумови:** є `ci.sh` і `ci.bat`, локальне складання проходить.

**Дії:** виконай [github-actions](../skills/github-actions/SKILL.md).

**Очікувані файли:** `.github/workflows/ci.yml`.

**Перевірка:** три ОС у matrix, у `run` лише `./ci.sh` і `ci.bat`.

**Помилка:** немає скриптів складання: спершу потрібна `/create-build`.

**Повторний запуск:** коректний `ci.yml` лишається без змін.
