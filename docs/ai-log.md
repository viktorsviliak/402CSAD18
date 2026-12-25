# Журнал взаємодії з AI

**Інструмент:** Claude (Anthropic). Агентські файли, код, тест і CI створив
Claude за завданням студента. Формат файлів агента сумісний з VS Code Copilot,
але в самому Copilot сценарій під час цієї роботи не запускався.

| № | Запит | Результат |
|---|---|---|
| 1 | Виконати лабораторну за методичкою, варіант 18: TypeScript, npm scripts, Vitest | Визначено структуру агента |
| 2 | Створити manifest `build-engineer` | Роль, правила, заборони, критерії завершення |
| 3 | Створити skills | `project-scaffold`, `build-and-test`, `github-actions` |
| 4 | Створити commands і оркестратор `init` | 6 файлів у `.github/prompts` |
| 5 | Перетворити `/check` на відтворювану перевірку | `scripts/check.mjs`, 11 перевірок |
| 6 | Виконати кроки `init` у `feature/hello-world` | Проєкт, тест, `ci.sh`, `ci.bat`, `ci.yml` |

## Помилка 1: кеш Vitest у Git
**Ознака.** Після `create-actions` перевірка 11 дала FAIL:
`node_modules/.vitest-cache/CACHEDIR.TAG` відстежується Git.

**Причина.** `check.mjs` запустили на `develop`, де ще не було ні
`package.json`, ні `.gitignore`. `npx vitest` створив кеш у `node_modules/`, а
`git add .` додав його до коміту з документацією.

**Виправлення.** Змінено інструкції агента, а не лише результат:
- `check.mjs` не запускає npm-інструменти, поки немає `package.json`;
- у manifest заборонено `git add .` до появи `.gitignore`;
- файли кешу прибрано з Git через `git rm --cached`.

Повторна перевірка: 11/11 PASS.

## Помилка 2: навмисно зламаний тест
У `BasicAddition` очікуване значення замінено з 5 на 6. `check.mjs` показав
`AssertionError: expected 5 to be 6`, `STATUS: FAILED` і код 1; `ci.sh` теж
завершився з кодом 1. Зміну скасовано.

## Прийняті рішення
- `/check` має окремий скрипт: таблиця PASS/FAIL не залежить від того, як
  модель перекаже вивід.
- `ci.yml` запускає тільки `ci.sh` і `ci.bat`, тому локально і в CI виконуються
  однакові кроки.
