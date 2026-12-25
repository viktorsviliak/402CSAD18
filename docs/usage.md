# Використання

Потрібні Git, Node.js 22.12 або новіший, VS Code з GitHub Copilot.

## Агент
1. Перейти на гілку `develop` і створити `feature/...`.
2. Copilot Chat, агент `build-engineer`, команда `/project-init`.
3. Перевірка результату: `/check` або `node scripts/check.mjs`.

## Проєкт
| Дія | Linux, macOS | Windows |
|---|---|---|
| Повне складання і тест | `./ci.sh` | `ci.bat` |
| Лише складання | `npm run build` | `npm run build` |
| Лише тести | `npm test` | `npm test` |
| Запуск | `node dist/hello.js` | `node dist\hello.js` |
