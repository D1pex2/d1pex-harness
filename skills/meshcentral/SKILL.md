---
name: meshcentral
description: >-
  Удаленное управление клиентскими и рабочими машинами через MeshCentral CLI
  (обертка E:\Tools\meshctrl\mc.ps1). Используй для получения списка групп и
  устройств, диагностики, чтения событий, скачивания файлов и (после
  согласования) выполнения команд или загрузки файлов на удаленные машины.
---

# Работа с MeshCentral через mc.ps1

Для всех операций с MeshCentral (адрес сервера указан в локальных правилах `local-infra.md`) используй безопасную обертку:

- PowerShell: `pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 <команда> [аргументы]`
- CMD-прокси: `E:\Tools\meshctrl\mc.cmd <команда> [аргументы]`

Внутри используется постоянная установка `E:\Tools\meshctrl\meshctrl.js`. По умолчанию обертка подключается к настроенному в ней серверу (другой сервер можно задать флагом `-Url wss://...`), читает учетные данные из переменных окружения пользователя Windows `MESH_USER` и `MESH_PASS` (fallback на `Process`) и передает их в дочерний процесс `node.exe` строго через переменные окружения `MESHCTRL_URL`, `MESHCTRL_LOGINUSER`, `MESHCTRL_LOGINPASS`.

## Правила безопасности

- Никогда не выводи значения `MESH_USER` и `MESH_PASS` в ответах, логах, скриптах, временных файлах и коммитах.
- Не вызывай `meshctrl.js` напрямую в обход `mc.ps1` с передачей логина или пароля в аргументах CLI (`--loginuser`, `--loginpass`): аргументы командной строки видны в списке процессов и истории команд.
- В MeshCentral подключены боевые машины клиентов. Read-only запросы можно выполнять без согласования; любые активные и тем более деструктивные действия выполняй только после явного согласования с пользователем.

## Read-only команды (без согласования)

Список групп устройств (JSON):

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 listdevicegroups --json
```

Список устройств (все или с фильтром):

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 listdevices --json
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 listdevices --group "<имя_группы>" --json
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 listdevices --filter "<строка_фильтра>" --json
```

Подробная информация об устройстве:

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 deviceinfo --id "<device_id>" --json
```

События сервера (с ограничением по количеству или по устройству):

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 listevents --limit 50 --json
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 listevents --id "<device_id>" --limit 20 --json
```

Скачать файл с удаленной машины (в `meshctrl.js` удаленный файл задается флагом `--file`, локальная папка флагом `--target`):

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 download --id "<device_id>" --file "C:\path\remote.log" --target "C:\temp"
```

Справка по любой команде `meshctrl`:

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 help runcommand
```

## Активные команды (строго после согласования)

Выполнение команды на удаленной машине (`--reply` возвращает вывод команды, `--powershell` запускает в Windows PowerShell):

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 runcommand --id "<device_id>" --run "<команда>" --reply
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 runcommand --id "<device_id>" --run "<команда>" --powershell --reply
```

Загрузка локального файла на удаленную машину (`--file` задает локальный файл, `--target` задает удаленную папку):

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 upload --id "<device_id>" --file "C:\local\file.txt" --target "C:\temp"
```

К активным командам также относятся `shell`, `devicemessage`, `devicetoast`, `deviceopenurl`, `groupmessage`, `grouptoast`. Перед запуском обязательно согласуй конкретное устройство и действие с пользователем.

## Деструктивные и административные команды (заблокированы в mc.ps1)

В `mc.ps1` заблокированы команды: `removedevice`, `devicepower`, `removeuser`, `removedevicegroup`, `removeusergroup`, `removeallusersfromusergroup`, `broadcast`, `adduser`, `edituser`, `config`, `addlocaldevice`, `addamtdevice`, `editdevice`, `editdevicegroup`, `movetodevicegroup`, `addusertodevice`, `removeuserfromdevice`, `addusertodevicegroup`, `removeuserfromdevicegroup`, `addtousergroup`, `removefromusergroup`, `logintokens`.

При попытке запуска без разрешения обертка завершает работу с кодом `2` и ничего не отправляет на сервер. Выполнение допускается только после прямого указания пользователя с явной передачей флага `-AllowDangerous`:

```powershell
pwsh -NoProfile -File E:\Tools\meshctrl\mc.ps1 -AllowDangerous devicepower --id "<device_id>" --reset
```
