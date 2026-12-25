# Архітектура агента

## Які проблеми вирішує
Створення каркаса, складання, тесту і CI вручну щоразу виходить трохи
по-різному. Агент виконує ці кроки за однаковими інструкціями та не повідомляє
про успіх без перевірки.

## Відповідність файлів ролям
Використано формат VS Code Copilot.

| Роль | Файл |
|---|---|
| Manifest | `.github/agents/build-engineer.agent.md` |
| Skill: каркас | `.github/skills/project-scaffold/SKILL.md` |
| Skill: складання і тест | `.github/skills/build-and-test/SKILL.md` |
| Skill: CI | `.github/skills/github-actions/SKILL.md` |
| Commands | `.github/prompts/*.prompt.md` |
| Orchestrator | `.github/prompts/project-init.prompt.md` |
| Автоматична перевірка | `scripts/check.mjs` |

## Commands
`/git-init`, `/create-project`, `/create-build`, `/create-actions`, `/check`
та оркестратор `/project-init`.

## Дані між етапами
| Етап | Отримує | Передає далі |
|---|---|---|
| git-init | репозиторій | `.gitignore` |
| create-project | `language`, `project_name` | `src/*.ts` |
| create-build | `src/*.ts` | `package.json`, тест, `ci.sh`, `ci.bat` |
| create-actions | `ci.sh`, `ci.bat` | `.github/workflows/ci.yml` |
| check | увесь проєкт | таблиця PASS/FAIL, код завершення |

## Обробка помилок
`/project-init` перевіряє кожен крок і зупиняється на першій помилці: називає крок,
причину і спосіб виправлення. Успіх можливий лише після `STATUS: PASSED`.
`scripts/check.mjs` повертає код 1, якщо не пройшла хоча б одна перевірка.
