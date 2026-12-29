# Сторонние проекты

Эти компоненты устанавливаются отдельно. Используйте актуальную инструкцию для Codex, Antigravity или Claude Code в исходном репозитории. Ссылки не означают, что весь список обязателен.

## Процесс разработки и навыки

| Проект | Зачем нужен |
| --- | --- |
| [obra/superpowers](https://github.com/obra/superpowers) | Уточнение задачи, планы, разработка, отладка, ревью и проверка завершения. В Antigravity устанавливается штатным плагином из маркетплейса (`antigravity-plugins-partners/plugin/superpowers`), в Codex и Claude Code - через их каталог плагинов. Выберите один источник без дублей. |
| [mattpocock/skills](https://github.com/mattpocock/skills) | `domain-modeling` для терминов и модели предметной области (интерактивное интервью в Antigravity закрывается встроенным `/grill-me`). |
| [Nikolay-Shirokov/cc-1c-skills](https://github.com/Nikolay-Shirokov/cc-1c-skills) | Создание и изменение объектов 1С, форм, макетов, расширений и обработок, работа с базами и веб-клиентом. Есть варианты для разных агентов и рантаймов. |
| [tenfoldmarc/llm-council-skill](https://github.com/tenfoldmarc/llm-council-skill) | Совет моделей для разбора вопросов; нужна отдельная настройка провайдеров. |
| [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Проектирование, верстка и ревью UI/UX: стили, палитры, типографика, графики и дизайн-системы. Устанавливается через CLI (`ui-ux-pro-max-cli`), маркетплейс Claude Code или в Antigravity командой `agy plugin install`. |
| [openai/skills](https://github.com/openai/skills) | Публичные навыки и инструменты установки навыков для Codex. Состав может отличаться от встроенного набора приложения. |

## MCP

| Проект | Зачем нужен |
| --- | --- |
| [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) | Управление браузером и проверка интерфейсов. |
| [alonehobo/BslEdit](https://github.com/alonehobo/BslEdit) | Просмотр форм и макетов 1С через MCP установленного приложения. |
| [Regsorm/bsl-context](https://github.com/Regsorm/bsl-context) | Контекст типов и API платформы 1С. В моем окружении используется Rust-реализация. |
| [Regsorm/code-index-mcp](https://github.com/Regsorm/code-index-mcp) | Индексация и поиск по исходному коду. |

Серверы настраиваются локально. Конфиги клиентских баз, адреса, учетные данные и готовые config.toml или mcp_config.json сюда не входят. Встроенные инструменты приложения не нужно дублировать отдельным MCP-сервером.

## Плагины и приложения

- [OpenAI Plugins](https://github.com/openai/plugins) - публичный каталог плагинов Codex.
- [Antigravity Plugins](https://antigravity.google/docs/plugins) - плагины Antigravity через `Customizations > Marketplace` или `agy plugin install <имя-или-url>` (включая импорт совместимых плагинов из GitHub). В текущем окружении Antigravity подключены:
  - `superpowers` (`antigravity-plugins-partners/plugin/superpowers`) - методология разработки, планы, отладка и ревью.
  - `chrome-devtools-plugin` - отладка браузера, LCP, a11y, cookies и утечек памяти через Chrome DevTools MCP.
  - Google Workspace (`gdrive`, `gmail`, `gsheets`, `gcalendar`, `gdocs`) - работа с Диском, почтой, таблицами, календарём и документами.
  - `1c-skills` и `ui-ux-pro-max` - навыки разработки 1С и UI/UX-дизайна.
  - `d1pex-harness` - локальный плагин с правилами (`antigravity.md`), хуками 1С и MCP (`bsl-context`, `code-index`, `one-c-form-viewer`, `playwright`).
  - `swarm` - встроенный плагин роя агентов (`/swarm`).
- [Telepath](https://github.com/Lemma-Company/telepath-plugin) - подключение Telegram через соответствующий плагин.
- GitHub, Google Workspace, документы, таблицы, презентации и другие приложения устанавливаются через каталог вашего агента и требуют отдельной авторизации. У части встроенных компонентов нет подтвержденного отдельного публичного репозитория.

Не копируйте чужой кэш плагинов и настройки аккаунта. Версии внешних проектов меняются; ориентируйтесь на их актуальные README, а не на номера из чужой установки.
