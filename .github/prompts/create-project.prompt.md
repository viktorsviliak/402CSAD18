---
description: "Створює каркас Hello World на TypeScript"
agent: build-engineer
---
# /create-project

**Передумови:** є Git-репозиторій і `.gitignore`.

**Дії:** виконай [project-scaffold](../skills/project-scaffold/SKILL.md) з
`language=TypeScript`, `project_name=hello`.

**Очікувані файли:** `src/hello.ts`, `src/calculator.ts`.

**Перевірка:** обидва файли існують, `src/hello.ts` містить `Hello, World!`.

**Помилка:** файл існує з іншим вмістом: покажи різницю і зупинись.

**Повторний запуск:** наявні коректні файли лишаються без змін.
