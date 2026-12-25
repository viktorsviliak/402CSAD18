---
description: "Налаштовує складання npm scripts і тест Vitest"
agent: build-engineer
---
# /create-build

**Передумови:** є `src/hello.ts` і `src/calculator.ts`; `node -v` не нижче 22.12.

**Дії:** виконай [build-and-test](../skills/build-and-test/SKILL.md).

**Очікувані файли:** `package.json`, `package-lock.json`, `tsconfig.json`,
`tests/calculator.test.ts`, `ci.sh`, `ci.bat`.

**Перевірка:** `./ci.sh` (Windows: `ci.bat`) завершується з кодом 0.

**Помилка:** покажи крок, що впав, і його вивід. Тест не послаблюй.

**Повторний запуск:** scripts і залежності не дублюються.
