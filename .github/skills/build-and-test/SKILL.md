---
name: build-and-test
description: "Налаштовує npm scripts, компілятор TypeScript, тест Vitest і скрипти ci.sh та ci.bat. Застосовувати після project-scaffold."
---

# Skill: build-and-test

## Вхід
`src/hello.ts` і `src/calculator.ts`.

## Вихід
- `package.json`: `name=hello`, `private=true`, `type=module`,
  `engines.node >=22.12`, scripts:
  - `build`: `tsc -p tsconfig.json`
  - `test`: `vitest run`
  - `start`: `node dist/hello.js`
  - devDependencies: `typescript`, `vitest`, `@types/node`;
- `package-lock.json`: створює `npm install`;
- `tsconfig.json`: `rootDir=src`, `outDir=dist`, `module` і
  `moduleResolution` = `NodeNext`, `target=ES2022`, `strict=true`,
  `include=["src"]`;
- `tests/calculator.test.ts`: тест `BasicAddition`, `add(2, 3)` дорівнює `5`;
- `ci.sh` (`set -euo pipefail`) і `ci.bat` (`call npm`, після кожного кроку
  `if errorlevel 1 exit /b 1`). Кроки однакові: `npm ci`, `npm run build`,
  `npm test`, запуск `node dist/hello.js`.

`ci.sh` має бути виконуваним у Git: `git update-index --chmod=+x ci.sh`.

## Перевірки
- `npm run build` завершується з кодом 0, існує `dist/hello.js`;
- `npm test` показує пройдений тест `BasicAddition`;
- `node dist/hello.js` друкує `Hello, World!`;
- `git ls-files -s ci.sh` починається з `100755`.

## Приклад
Вхід: каркас із project-scaffold.
Результат: `./ci.sh` проходить на чистому клоні репозиторію.

## Типові помилки
- `npm ci` падає без `package-lock.json`: виконати `npm install`, додати файл;
- `ci.bat` обривається після першого `npm`: перед `npm` потрібен `call`;
- `ERR_MODULE_NOT_FOUND`: в імпорті бракує розширення `.js`.
