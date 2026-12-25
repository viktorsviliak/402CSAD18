# 402CSAD18

**Студент:** Свіляк Віктор Юрійович, група КІ-402
**Варіант:** 18 (TypeScript, npm scripts, Vitest)

AI-агент `build-engineer` створює кросплатформний проєкт Hello World,
налаштовує складання, юніт-тест і GitHub Actions для Windows, Linux і macOS.

## Запуск агента
1. Відкрити репозиторій у VS Code з GitHub Copilot.
2. У Copilot Chat вибрати агента `build-engineer`.
3. Виконати `/project-init`.

Окремі команди: `/git-init`, `/create-project`, `/create-build`,
`/create-actions`, `/check`.

## Запуск проєкту
```
npm ci
npm run build
node dist/hello.js
```

Документація: [архітектура](docs/architecture.md), [використання](docs/usage.md),
[журнал AI](docs/ai-log.md).
