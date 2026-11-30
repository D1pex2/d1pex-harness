---
name: composing-1c-queries
description: "Составление и отладка запросов на языке запросов 1С: структура, виртуальные таблицы (в т.ч. бухучет), соединения, временные таблицы, итоги и параметры. Используй при написании, фильтрации и анализе запросов 1С."
---

# Composing 1C Queries

Rules and patterns for writing correct 1C:Enterprise query language (язык запросов 1С).
Queries are executed via the `execute_query` tool/endpoint.

## CRITICAL: Verify Metadata Before Querying

**NEVER guess or invent metadata object names, attribute names, or tabular section names.** 1C configurations vary greatly - object and field names are unique to each database.

Before composing a query, if you are not certain about the exact names, **use `get_metadata` or any other available tool to retrieve 1C configuration metadata** to discover:
- Available metadata objects (catalogs, documents, registers, etc.)
- Object attributes (реквизиты) and their types
- Tabular sections (табличные части) and their columns
- Register dimensions, resources, and attributes

**Workflow:** retrieve metadata → confirm names → compose query → **validate query** → execute query

A query with a wrong object or field name will fail with a runtime error. Spending one call on metadata retrieval is always cheaper than debugging a failed query.

## Имена таблиц и полей из AI-EDT

Если сервер AI-EDT подключен, имена не угадываются, а берутся у него - `insights operation=describe_db_tables`
(отдельное имя `describe_db_tables` тоже работает). Инструмент показывает, во что объект превращается в
базе данных: основную таблицу, по одной на каждую табличную часть, виртуальные таблицы регистра
(остатки, обороты, срезы) с их параметрами, таблицу изменений и перерасчеты регистра расчета. Имена
таблиц и полей отдаются сразу на двух языках, с типами полей, готовыми к подстановке после `ИЗ`.

Это дешевле, чем писать запрос по памяти и ловить ошибки имен по одной через `validate_query`: за один
вызов видно все, что вообще можно выбрать.

## Validate Query via AI-EDT

Если сервер AI-EDT подключен (инструменты `ai-edt` доступны), **обязательно проверяй запрос** перед выполнением через `validate_query`:
- Проверяет синтаксис и семантику в контексте реального проекта
- Для запросов СКД: `dcsMode=true`
- Ловит ошибки имен таблиц, полей, типов до выполнения

**Formatting:** Always write the entire query text in a **single line**. Do not use line breaks or multiline formatting.

## Query Structure

Canonical order of clauses (required section marked, rest optional):

```
ВЫБРАТЬ [РАЗРЕШЕННЫЕ] [РАЗЛИЧНЫЕ] [ПЕРВЫЕ <N>]
    <field list>
ИЗ
    <data sources>
[ГДЕ <condition>]
[СГРУППИРОВАТЬ ПО <fields>]
[ИМЕЮЩИЕ <condition>]

[ОБЪЕДИНИТЬ [ВСЕ]
ВЫБРАТЬ ...]

[УПОРЯДОЧИТЬ ПО <fields> [ВОЗР | УБЫВ]]
[АВТОУПОРЯДОЧИВАНИЕ]

[ИТОГИ <aggregate expressions> ПО [ОБЩИЕ] <control points>]
```

**Keywords:**

| Keyword | Meaning |
|---------|---------|
| `ВЫБРАТЬ` | SELECT - mandatory, starts the query |
| `РАЗРЕШЕННЫЕ` | Respect row-level security (RLS). Use by default for safety |
| `РАЗЛИЧНЫЕ` | DISTINCT - remove duplicate rows |
| `ПЕРВЫЕ N` | Return only first N rows (1C has no LIMIT keyword - this is the only way) |
| `ИЗ` | FROM - data sources |
| `ГДЕ` | WHERE - row filter |
| `СГРУППИРОВАТЬ ПО` | GROUP BY |
| `ИМЕЮЩИЕ` | HAVING - group filter |
| `ОБЪЕДИНИТЬ [ВСЕ]` | UNION [ALL] |
| `УПОРЯДОЧИТЬ ПО` | ORDER BY. `ВОЗР` = ASC, `УБЫВ` = DESC |
| `АВТОУПОРЯДОЧИВАНИЕ` | Auto-order by presentation (rarely used) |
| `ИТОГИ` | TOTALS - compute aggregate subtotals |

Comments: `// single-line only`.

Minimal example:

```
ВЫБРАТЬ Ссылка, Наименование
ИЗ Справочник.Контрагенты
ГДЕ НЕ ПометкаУдаления
```

## Table Names and Sources

Every 1C metadata object has a fixed query-name pattern. Use exact names from `get_metadata`.

### Real tables

| Object type | Query name pattern | Example |
|-------------|-------------------|---------|
| Catalog | `Справочник.<Name>` | `Справочник.Номенклатура` |
| Document | `Документ.<Name>` | `Документ.РеализацияТоваровУслуг` |
| Document tabular section | `Документ.<Name>.<Section>` | `Документ.РеализацияТоваровУслуг.Товары` |
| Accumulation register | `РегистрНакопления.<Name>` | `РегистрНакопления.ОстаткиТоваров` |
| Information register | `РегистрСведений.<Name>` | `РегистрСведений.КурсыВалют` |
| Accounting register | `РегистрБухгалтерии.<Name>` | `РегистрБухгалтерии.Хозрасчетный` |
| Chart of accounts | `ПланСчетов.<Name>` | `ПланСчетов.Хозрасчетный` |
| Chart of characteristic types | `ПланВидовХарактеристик.<Name>` | `ПланВидовХарактеристик.ВидыСубконто` |
| Calculation register | `РегистрРасчета.<Name>` | `РегистрРасчета.Начисления` |
| Business process | `БизнесПроцесс.<Name>` | `БизнесПроцесс.Согласование` |
| Task | `Задача.<Name>` | `Задача.ЗадачаИсполнителя` |

### Enum values and predefined items

```
// Enum value (used in conditions, not as a table):
ЗНАЧЕНИЕ(Перечисление.ТипыЦен.Оптовая)

// Predefined catalog item:
ЗНАЧЕНИЕ(Справочник.Валюты.USD)

// Empty reference:
ЗНАЧЕНИЕ(Справочник.Контрагенты.ПустаяСсылка)
```


### Detailed Reference Modules (load as needed)

Read only the reference file relevant to the current query:

| Topic | File |
| :--- | :--- |
| Virtual tables (info/accumulation/accounting registers) and table aliases | [references/virtual-tables.md](references/virtual-tables.md) |
| Hierarchical catalogs, compound-type dereferencing, NULL, UNION, WHERE/HAVING, Joins, GROUP BY/TOTALS | [references/fields-joins-and-filters.md](references/fields-joins-and-filters.md) |
| Temporary tables, parameters, reference comparison, common query patterns | [references/temp-tables-and-patterns.md](references/temp-tables-and-patterns.md) |

## References

- [Query syntax reference](references/query-syntax-reference.md) - ВЫБОР (CASE), ОБЪЕДИНИТЬ, УПОРЯДОЧИТЬ ПО, ИТОГИ, ПОДОБНО patterns, ССЫЛКА, subqueries
- [Optimization and caveats](references/optimization-and-pitfalls.md) - index strategy, ИЛИ alternatives, compound types, virtual table rules, RLS impact
- [Functions and expressions](references/functions-and-expressions.md) - aggregate, date, string, type, math functions and type casting with ВЫРАЗИТЬ
