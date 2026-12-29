# Установка d1pex-harness для агента

Цель: установить эту обвязку на другой ПК автора или ПК коллеги. Сторонние компоненты устанавливай нативно из исходных репозиториев. Локальные навыки, правила и хуки раскладывай через `scripts/sync-harness.ps1` (`-Mode Link` на рабочей машине или `-Mode Copy` для переноса) либо вручную файлами. Настройка выполняется на целевом ПК, без доступа к исходной машине автора.

## 1. Определи состав

Проверь агент, ОС, область установки и уже установленные компоненты. Если неясно, нужен Codex, Antigravity или Claude Code и личная или проектная установка, уточни это одним вопросом.

Прочитай [README.md](README.md), [AGENTS.md](AGENTS.md) и [SOURCES.md](SOURCES.md). Покажи состав изменений. Сохрани резервные копии заменяемых файлов вне репозитория. Выполняй уже согласованный объем без повторных разрешений.

На целевом ПК проверь зависимости:

- Установленный и авторизованный [Codex](https://developers.openai.com/codex/quickstart), [Antigravity](https://antigravity.google/docs/getting-started) или [Claude Code](https://code.claude.com/docs/en/quickstart).
- Git для получения репозиториев, Node.js для хуков, Python 3.12+ для Python-скриптов навыков.
- Для PowerShell-навыков 1С - Windows и подходящий PowerShell. Для shell-скриптов - Bash, например из Git for Windows.
- Платформа 1С, OneScript, браузерные утилиты и MCP нужны только соответствующим операциям. Требования бери из выбранных SKILL.md и README проектов.

Проверь версии доступных команд. Отсутствующие компоненты устанавливай штатным способом для этой ОС в согласованном объеме. Используй фактические пути целевого ПК. Если нужна платформа 1С, согласуй ее версию и установку отдельно; наличие навыка не предоставляет лицензию или доступ к базе.

```bash
git -c core.longpaths=true clone https://github.com/D1pex2/d1pex-harness.git
cd d1pex-harness
```

## 2. Установи сторонние компоненты

Открой выбранные источники из [SOURCES.md](SOURCES.md) и используй актуальную нативную инструкцию для нужного агента.

- Superpowers: в Codex установи через Plugins или `/plugins`. В Antigravity установи штатный плагин `superpowers` через `Customizations > Marketplace` (`antigravity-plugins-partners/plugin/superpowers`) и не держи его копии в `~/.gemini/config/plugins/d1pex-harness/skills/` или `~/.gemini/config/skills/`, чтобы не плодить дубли. В Claude Code используй `/plugin install superpowers@claude-plugins-official`, как описывает upstream, либо подключи навыки по одному; `using-superpowers` не подключай: его требование вызывать навык до любого ответа противоречит правилу предлагать навык и ждать ответа.
- 1C Skills: выбери вариант для Codex, Antigravity или Claude Code, PowerShell или Python по README проекта. Не включай несколько копий одного набора. В Antigravity при установке `1c-skills` вместе с `d1pex-harness` не переноси `1c-storage-ops` (используй `db-repo` из `1c-skills`) и `1c-web-session` (используй `web-*`), а в `1c-skills` убери в `skills_disabled` дубли `support-edit`, `epf-bsp-add-command` и `epf-bsp-init` (остаются `1c-support-state`, `1c-bsp-command`, `1c-bsp-registration`). В Claude Code при плагине `1c-skills` тоже не подключай `1c-storage-ops` и `1c-web-session` в `~/.claude/skills/`.
- Отдельные навыки и плагины: используй штатный способ установки агента - в Codex при необходимости встроенный skill-installer, в Antigravity `agy plugin install <url-или-имя>` (или `Customizations > Marketplace`).
- MCP: установи сервер по README и настрой его в клиенте агента (для Codex - `~/.codex/config.toml`, для Antigravity - `~/.gemini/config/mcp_config.json`, для Claude Code - `claude mcp add` с областью user, транспорты `stdio` и Streamable HTTP `url`). Пути к программам и параметры определяй на машине пользователя.

Не копируй кэш плагинов. Приложения аккаунта устанавливаются и авторизуются отдельно. Конфигурацию клиентских баз, токены и пароли этот репозиторий не содержит.

## 3. Перенеси мои навыки

Выбери нужные каталоги из [skills/](skills). Копируй каталог целиком: SKILL.md, скрипты, references, справочники и шаблоны. Удаление скриптов или ресурсов может сделать навык неработоспособным.

| Агент | Личная установка | Установка в проект |
| --- | --- | --- |
| Codex | `~/.agents/skills/` (общие) и `~/.codex/skills/` (только Codex) | `<проект>/.agents/skills/` |
| Antigravity | `~/.agents/skills/` (обычные папки, не NTFS Junction на Windows) | `<проект>/.agents/skills/` |
| Claude Code | `~/.claude/skills/` | `<проект>/.claude/skills/` |

Источники: [навыки Codex](https://learn.chatgpt.com/docs/build-skills), [навыки Antigravity](https://antigravity.google/docs/skills), [навыки Claude Code](https://code.claude.com/docs/en/skills).

Существующие навыки не затирай вслепую: сравни версии, ресурсы и локальные изменения. Один навык устанавливай одним способом (в Antigravity не дублируй один и тот же навык в `~/.gemini/config/skills/` и внутри плагина в `~/.gemini/config/plugins/`).

Для Claude Code проверь названия инструментов, команды и ссылки на другие навыки. Локальный набор ориентирован прежде всего на Codex и Antigravity; наличие SKILL.md не доказывает совместимость всех его скриптов с другой платформой.

## 4. Перенеси правила

Для Codex объедини содержимое [AGENTS.md](AGENTS.md) с действующим личным или проектным AGENTS.md. На новом ПК без такого файла скопируй его целиком. Для ПК коллеги сохрани его личные предпочтения и уточни только конфликтующие правила. [rules/quality-check.md](rules/quality-check.md) размести в каталоге rules рядом с этим AGENTS.md либо исправь относительную ссылку на фактическое расположение.

Для Antigravity используй [antigravity.md](antigravity.md) (собран из `rules/core.md` + `rules/antigravity.md`; чек-лист качества вынесен в `rules/quality-check.md`). Скрипт `scripts/sync-harness.ps1` добавляет YAML frontmatter `trigger: always_on`, при наличии дописывает gitignored `rules/local-infra.md` и раскладывает итог в `~/.gemini/config/plugins/d1pex-harness/rules/antigravity.md`. При ручной установке без плагина файл можно объединить с личным `~/.gemini/config/AGENTS.md` (standalone `AGENTS.md` работает без frontmatter; файлы в `rules/*.md` подгружаются Antigravity только при наличии `trigger:`).

Для Claude Code перенеси подходящие правила в личный `~/.claude/CLAUDE.md` или проектный CLAUDE.md. Протокол качества размести рядом в rules или исправь ссылку. Сохрани предпочтения пользователя и действующие правила его проектов.

Не заменяй целиком рабочие `config.toml`, `settings.json`, `mcp_config.json`, `config.json`, `AGENTS.md` или `CLAUDE.md` готовой копией. Не переноси пути, порты, адреса баз и параметры служб с чужой машины.

## 5. Подключи хуки

### Codex

Для этой версии хуков нужен локальный навык 1c-development-rules в `~/.agents/skills/`. Если выбран другой каталог навыков, укажи его в one-c-rules.js перед подключением.

1. Скопируй [one-c-rules.js](hooks/one-c-rules.js) и [one-c-detector.js](hooks/one-c-detector.js) в `~/.agents/hooks/`. Они должны лежать рядом.
2. В [шаблоне hooks.json](hooks/hooks.json) замени `<HOME>` фактическим домашним каталогом пользователя с прямыми слешами. Готовые команды должны ссылаться на существующие файлы. В кавычках предусмотрены пути с пробелами.
3. Объедини два события с hooks.json в фактическом CODEX_HOME. По умолчанию это `~/.codex/hooks.json`. Не регистрируй одинаковые обработчики повторно.

| Событие | Аргумент one-c-rules.js |
| --- | --- |
| SessionStart | `startup` |
| PreToolUse | `pre` |

Сам код хуков определяет домашний каталог автоматически. Детектор учитывает переменную CODEX_HOME. Состояние доставки создается в `~/.agents/hooks/one-c-runtime/`; переносить его между машинами не нужно.

Если обновляется прежний d1pex-harness, убери только его старые регистрации session-start.js, pre-tool-guard.js, post-tool-use.js и stop-check.js. Чужие обработчики сохраняй. Проверь также inline-хуки в config.toml, чтобы не получить дубли.

Источник: [официальная регистрация хуков Codex](https://learn.chatgpt.com/docs/config-file/config-advanced#hooks).

### Antigravity

Для хуков Antigravity нужен локальный навык `1c-development-rules` в `~/.gemini/config/skills/` (или в `~/.agents/skills/`, либо внутри установленного плагина в `~/.gemini/config/plugins/`). Хук находит его автоматически; при нестандартном пути можно задать переменную окружения `ONE_C_RULES_SKILL`.

1. Скопируй [one-c-rules-antigravity.js](hooks/one-c-rules-antigravity.js) и [one-c-detector.js](hooks/one-c-detector.js) в `~/.gemini/config/hooks/` (для проектной установки - в `<проект>/.agents/hooks/`). Файлы должны лежать рядом.
2. Объедини блок `"one-c-rules"` из [hooks/hooks.antigravity.json](hooks/hooks.antigravity.json) с `~/.gemini/config/hooks.json` (или `<проект>/.agents/hooks.json`). В Antigravity рабочий каталог команды хука совпадает с каталогом `hooks.json`, поэтому относительный путь `./hooks/one-c-rules-antigravity.js` работает без подстановки `<HOME>`. Не регистрируй одинаковые обработчики повторно.

| Событие | Аргумент one-c-rules-antigravity.js | Назначение |
| --- | --- | --- |
| SessionStart | `startup` | Доставить правила 1С при старте сессии в проекте 1С через `injectSteps` |
| PreInvocation | `pre` | Доставить правила 1С перед ходом модели, если признак 1С активен |
| PostToolUse (`matcher: "*"`) | `post` | Read-only фиксация активности 1С по файлам и MCP без влияния на разрешения |

Детектор читает `~/.gemini/config/mcp_config.json` и `mcp_config.json` установленных плагинов (учитывает `ANTIGRAVITY_CONFIG_DIR`). Состояние доставки создается в `one-c-runtime-antigravity/` рядом с хуком (или в `PLUGIN_DATA` внутри плагина); переносить его между машинами не нужно.

Источник: [хуки Antigravity](https://antigravity.google/docs/hooks).

### Claude Code

Используется тот же [one-c-rules.js](hooks/one-c-rules.js), что и для Codex, и навык `1c-development-rules` в `~/.agents/skills/`.

1. Скопируй [one-c-rules.js](hooks/one-c-rules.js) и [one-c-detector.js](hooks/one-c-detector.js) в `~/.agents/hooks/`, если их еще нет после настройки Codex.
2. В [шаблоне hooks.claude.json](hooks/hooks.claude.json) замени `<HOME>` домашним каталогом с прямыми слешами и объедини блок `hooks` с `~/.claude/settings.json`. Не регистрируй одинаковые обработчики повторно.

| Событие | Аргумент one-c-rules.js | Назначение |
| --- | --- | --- |
| SessionStart | `startup` | Доставить правила 1С при старте сессии в проекте 1С |
| UserPromptSubmit | `prompt` | Один раз на запрос распознать 1С по рабочей папке и путям в тексте запроса |
| PreToolUse (matcher на правки файлов и MCP 1С) | `pre` | Доставить правила до правки BSL вне проекта 1С |

PreToolUse без matcher не ставь: хук будет запускать node на каждое чтение, поиск и команду оболочки. Состояние доставки общее с Codex: `~/.agents/hooks/one-c-runtime/`.

В разрешениях `settings.json` указывай фактические имена инструментов MCP, например `mcp__bsl_context__get_member`, а не `getMember`: несовпадающее правило молча не действует.

Источник: [хуки Claude Code](https://code.claude.com/docs/en/hooks).

## 6. Проверь результат

- Открой новый чат. Проверь наличие навыков и чтение их ресурсов.
- Проверь фактическую активность плагинов (`agy plugin list --json` для Antigravity) и доступность выбранных MCP безопасными запросами без записи в клиентские системы.
- В Codex и Antigravity проверь обычный проект: правила 1С не должны добавляться.
- На отдельном тестовом проекте с `.v8-project.json` или при чтении тестового `.bsl` проверь доставку полного текста правил 1С. База для этого не требуется.
- Проверь отсутствие повторной доставки одинаковых правил в одной сессии и повтор после нового старта.
- Убедись, что старые настройки сохранены, в регистрации Codex нет незамененного `<HOME>`, а `hooks.json` и `mcp_config.json` валидны по JSON.

Установка внешних компонентов и проверка пользовательских сценариев 1С - разные действия. Базы проверяй только в согласованном объеме. Если запуск недоступен, перечисли, что проверено статически и что не запускалось.

Обновляй внешние компоненты нативно. Локальные файлы сравнивай с новой версией перед заменой. Для отмены восстанови измененные файлы из резервных копий и убери только добавленные этой установкой регистрации.

В отчете перечисли компоненты, версии, измененные файлы, расположение резервных копий и результаты проверки. Отдельно укажи, какие операции уже доступны на этом ПК, а каким еще нужны платформа 1С, MCP или авторизация. Секреты не выводи.
