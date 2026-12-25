---
name: github-actions
description: "Створює CI workflow для Windows, Linux і macOS. Застосовувати, коли готові ci.sh і ci.bat."
---

# Skill: github-actions

## Вхід
`ci.sh` і `ci.bat`.

## Вихід
`.github/workflows/ci.yml`:
- тригери `push` і `pull_request` для `develop` і `master`;
- `permissions: contents: read`;
- одна job `build` з `matrix.os`: `ubuntu-latest`, `windows-latest`,
  `macos-latest`, `fail-fast: false`;
- кроки: checkout, setup-node (Node.js 24), `./ci.sh` або `ci.bat`,
  збереження `dist/` як artifact `hello-<os>`.

У кроках `run` дозволено лише запуск `ci.sh` і `ci.bat`. Команди `npm`, `npx`
і `tsc` у workflow не пишуться: логіка складання живе у скриптах.

## Перевірки
- YAML коректний;
- присутні всі три ОС;
- у `run` немає нічого, крім `./ci.sh` і `ci.bat`;
- немає секретів.

## Приклад
Вхід: робочі `ci.sh` і `ci.bat`.
Результат: три зелені jobs і три artifacts.

## Типова помилка
`Permission denied` на Linux і macOS: `ci.sh` закомічено без права на
виконання. Дія: `git update-index --chmod=+x ci.sh`.
