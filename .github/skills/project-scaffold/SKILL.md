---
name: project-scaffold
description: "Створює каркас Hello World на TypeScript. Застосовувати, коли в репозиторії ще немає src/hello.ts."
---

# Skill: project-scaffold

## Вхід
- `language`: `TypeScript`;
- `project_name`: `hello`.

## Вихід
- `src/calculator.ts`: `export function add(a: number, b: number): number`;
- `src/hello.ts`: точка входу, друкує `Hello, World!`, а другим рядком
  приклад `2 + 3 = 5`, обчислений через `add`;
- `README.md`: створюється, лише якщо його немає.

Імпорти між модулями пиши з розширенням `.js`
(`import { add } from "./calculator.js"`): Node.js виконує їх як ES-модулі.

## Перевірки
- існують `src/hello.ts` і `src/calculator.ts`;
- `src/hello.ts` містить рядок `Hello, World!`;
- у `README.md` вказано команду запуску `node dist/hello.js`.

## Приклад
Вхід: `language=TypeScript, project_name=hello`.
Результат: два файли в `src/`, після складання `node dist/hello.js` друкує
`Hello, World!`.

## Типова помилка
`src/hello.ts` вже існує з іншим вмістом. Дія: показати різницю, зупинитися,
нічого не перезаписувати.
