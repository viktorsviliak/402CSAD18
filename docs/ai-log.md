# Журнал взаємодії з AI

**Інструменти:** Claude (Anthropic) і GitHub Copilot. Агентські файли, код, тест
і CI створив Claude за завданням студента. Готовий сценарій `/project-init`
запущено в Copilot у VS Code (запит 8).

| № | Запит | Результат |
|---|---|---|
| 1 | Виконати лабораторну за методичкою, варіант 18: TypeScript, npm scripts, Vitest | Визначено структуру агента |
| 2 | Створити manifest `build-engineer` | Роль, правила, заборони, критерії завершення |
| 3 | Створити skills | `project-scaffold`, `build-and-test`, `github-actions` |
| 4 | Створити commands і оркестратор | 6 файлів у `.github/prompts` |
| 5 | Перетворити `/check` на відтворювану перевірку | `scripts/check.mjs`, 11 перевірок |
| 6 | Виконати кроки оркестратора у `feature/hello-world` | Проєкт, тест, `ci.sh`, `ci.bat`, `ci.yml` |
| 7 | Усунути збіг назви з вбудованою `/init` | Команда `/project-init` |
| 8 | Copilot: `/project-init` | Усі кроки PASSED, 11/11 |

## Запуск у GitHub Copilot
25.12.2026, VS Code на Windows, агент `build-engineer`, 23 дії за 1 хв 3 с.
Файли проєкту вже були в репозиторії, тому це повторний запуск: агент перевірив
кожен крок, виконав `ci.bat` і `node scripts/check.mjs` та нічого не змінив.
Підсумок: 11/11, `STATUS: PASSED`, `git status` чистий.

Copilot також запропонував перенести prompt-файли у формат skills. Цього не
зроблено, бо завдання вимагає команди в `.github/prompts`.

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

## Помилка 3: назва команди-оркестратора
**Ознака.** Під час перевірки з'ясовано, що в VS Code Copilot уже є вбудована
команда `/init`, яка створює `.github/copilot-instructions.md`. Файл
`init.prompt.md` мав би таку саму назву команди.

**Виправлення.** Оркестратор перейменовано на `project-init` у промпті,
manifest, документації та `check.mjs`. Проєкт повторно перевірено: 11/11 PASS.

## Прийняті рішення
- `/check` має окремий скрипт: таблиця PASS/FAIL не залежить від того, як
  модель перекаже вивід.
- `ci.yml` запускає тільки `ci.sh` і `ci.bat`, тому локально і в CI виконуються
  однакові кроки.
