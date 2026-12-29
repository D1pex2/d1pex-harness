# d1pex-harness

Единая обвязка для **Codex**, **Antigravity** и **Claude Code** с упором на разработку 1С: модульные правила, навыки (skills), хуки автоподключения правил 1С и скрипт синхронизации без дублей.

## Архитектура

Все общие файлы хранятся в этом репозитории как единый источник правды и раскладываются по трем слоям через **NTFS Junction** (`-Mode Link`) или копирование (`-Mode Copy`):

- **Слой `shared` (`~/.agents/skills/` + `~/.claude/skills/`)** - общие навыки для Codex, Antigravity и Claude Code (в `~/.agents/skills/` копируются обычными каталогами через `-ForceCopy`, так как Antigravity на Windows не индексирует NTFS Junction; в `~/.claude/skills/` - через Junction).
- **Слой `codexOnly` (`~/.codex/skills/`)** - навыки, нужные только Codex (`superpowers-extras`), чтобы не засорять контекст Antigravity.
- **Локальный плагин Antigravity (`~/.gemini/config/plugins/d1pex-harness/`)** - правила (`antigravity.md`), хуки и MCP; методологические навыки Superpowers в Antigravity подключаются через официальный плагин `superpowers` без дублей.
- **Внешние наборы (`externalSkillPacks`)** - сторонние плагины, которые нужно пробросить в другие агенты (например, `ui-ux-pro-max` из плагина Antigravity -> `~/.codex/skills/` и `~/.claude/skills/`).
- **Хуки (`hooks/`)** - единый каталог хуков линкуется в `~/.agents/hooks/` (Codex + Claude) и `~/.gemini/config/plugins/d1pex-harness/hooks/` (Antigravity).

## Структура репозитория

```text
d1pex-harness/
├── harness-layout.json       # Декларативная карта слоев, правил, хуков и очистки
├── scripts/
│   └── sync-harness.ps1      # Синхронизация (Link / Copy / DryRun) и проверка 0 дублей
├── rules/
│   ├── core.md               # Единое краткое ядро правил для всех агентов
│   ├── codex.md              # Платформенная дельта для Codex
│   ├── antigravity.md        # Платформенная дельта для Antigravity
│   ├── claude.md             # Платформенная дельта для Claude Code
│   ├── local-infra.md        # Локальная карта серверов и дисков (gitignored, подключается только при sync)
│   └── quality-check.md      # Подробный чек-лист самопроверки для немелких задач
├── AGENTS.md                 # Сгенерированные правила для Codex (core + codex)
├── antigravity.md            # Сгенерированные правила для Antigravity (core + antigravity)
├── CLAUDE.md                 # Сгенерированные правила для Claude Code (core + claude)
├── hooks/                    # Автоподключение 1c-development-rules по признакам проекта 1С
├── skills/                   # 24 навыка (1С, БСП, ЗУП, запросы, сервисы, среда)
├── INSTALL.md                # Подробная инструкция установки
├── SOURCES.md                # Сторонние плагины и MCP-серверы
└── NOTICE.md                 # Уведомления об источниках и лицензиях
```

## Быстрый старт и обновление

Синхронизация всех трех агентов на рабочей машине (NTFS Junction напрямую в репозиторий):

```powershell
pwsh -NoProfile -File .\scripts\sync-harness.ps1 -Mode Link
```

Предпросмотр без изменений:

```powershell
pwsh -NoProfile -File .\scripts\sync-harness.ps1 -Mode Link -DryRun
```

Развертывание копированием (для новой машины или без junction):

```powershell
pwsh -NoProfile -File .\scripts\sync-harness.ps1 -Mode Copy
```

### Как редактировать и обновлять

- **Правка существующего навыка или хука:** редактируйте файл прямо в `skills/` или `hooks/` - в режиме `Link` изменения действуют в Codex, Antigravity и Claude мгновенно.
- **Правка общих правил:** редактируйте `rules/core.md` (или дельту `rules/<agent>.md`), затем запустите `scripts/sync-harness.ps1` - скрипт пересоберет `AGENTS.md`, `antigravity.md` (с `trigger: always_on`) и `CLAUDE.md` и разложит их по всем агентам.
- **Добавление или удаление навыка:** обновите `harness-layout.json` и запустите `scripts/sync-harness.ps1` - скрипт обновит ссылки и проверит, что дублей `0`.

## Состав навыков (`skills/`)

### Разработка и архитектура 1С
| Навык | Назначение |
| :--- | :--- |
| `1c-development-rules` | Обязательное ядро правил 1С (автоподключается хуками) + тематические модули в `references/` (запросы, метаданные/версионирование, формы, ловушки инструментов, безопасный режим) |
| `1c-architecture-patterns` | Архитектурные паттерны и разделение ответственности в конфигурациях и расширениях 1С |
| `1c-code-review` | Ревью кода 1С по базе правил и типовых дефектов |
| `1c-bsl-validate` | Статическая проверка модулей BSL и синтаксиса |
| `1c-config-index` | Работа с индексом конфигурации (`code-index`) |
| `1c-support-state` | Проверка и учет состояния поддержки объектов конфигурации |
| `1c-refactor-equivalence-check` | Проверка эквивалентности рефакторинга через `1cv8c /Execute` с построчным сравнением |

### Запросы 1С
| Навык | Назначение |
| :--- | :--- |
| `composing-1c-queries` | Составление и отладка запросов 1С (модульная структура в `references/`) |
| `1c-query-validate` | Проверка корректности текстов запросов 1С |
| `1c-query-optimization` | Диагностика и оптимизация производительности запросов 1С |

### БСП, ЗУП, расширения, обработки и тесты
| Навык | Назначение |
| :--- | :--- |
| `1c-bsp-api` | Офлайн-справочник API БСП (модули, методы, сигнатуры, контексты) |
| `1c-ssl-patterns` | Прикладные сценарии БСП (порядок вызовов, механизмы, антипаттерны) |
| `1c-bsp-registration` | Регистрация дополнительных отчетов и обработок в БСП |
| `1c-bsp-command` | Добавление команд в внешние обработки и отчеты БСП |
| `1c-cfe-full-cycle` | Полный цикл работы с расширением конфигурации (CFE) |
| `1c-epf-full-cycle` | Полный цикл разработки и сборки внешней обработки (EPF) |
| `1c-vanessa-steps` | Реестр 1569 шагов Vanessa Automation и валидация `.feature`-сценариев |
| `zup-hr-api-reference` | Справочник API 1С:ЗУП 3.1 (кадры, расчеты, СФР/СЭДО) |

### Среда, репозитории и инструменты
| Навык | Назначение |
| :--- | :--- |
| `init-1c-repo` | Инициализация Git-репозитория 1С-проекта из серверной базы |
| `setup-1c-workspace` | Настройка индексов (`code-index`, `bsl-context`) и `.v8-project.json` проекта |
| `eskiz-work-description` | Подготовка plain-text описания для документа «Работа» в 1С Эскиз |
| `meshcentral` | Безопасное удаленное управление машинами через MeshCentral CLI (`mc.ps1`) |
| `new-service-blueprint` | Стандарт полного цикла проектирования, безопасности, CI/CD и запуска нового сервиса |
| `superpowers-extras` | Дополнения к Superpowers (только Codex и Claude) |

## Сторонние компоненты

Плагины (`1c-skills`, `superpowers`, `ui-ux-pro-max`, `chrome-devtools-plugin`, Google Workspace `gdrive`/`gmail`/`gsheets`/`gcalendar`/`gdocs`, встроенный `swarm`), сторонние навыки (`domain-modeling`) и MCP-серверы (`bsl-context`, `code-index`, `one-c-form-viewer`, `playwright`) устанавливаются отдельно - см. [SOURCES.md](SOURCES.md) и [INSTALL.md](INSTALL.md).
