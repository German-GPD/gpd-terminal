# GERMAN-GPD TERMINAL

Единая системная панель для PowerShell, CMD, Bash, Zsh и Fish.

PowerShell остаётся самой подробной версией для Windows. Bash и Zsh используют общий POSIX-движок для Linux и macOS; Fish вызывает тот же движок через Bash. CMD запускает полную Windows-панель PowerShell.

## Установка

Открой сайт проекта: https://german-gpd.github.io/gpd-terminal/

Выбери свою оболочку и следуй инструкции. Для Bash, Zsh, Fish и CMD скачивается полный репозиторий, поскольку им требуется общее ядро.

| Оболочка | Конфиг | Инструкция |
|---|---|---|
| PowerShell 5.1+ / 7 | [PowerShell](powershell/gpd-terminal.ps1) | [Установка](powershell-gpd-terminal.mb) |
| Windows CMD | [CMD](cmd/gpd-terminal.cmd) | [Установка](cmd-gpd-terminal.mb) |
| Bash | [Bash](bash/gpd-terminal.bash) | [Установка](bash-gpd-terminal.mb) |
| Zsh | [Zsh](zsh/gpd-terminal.zsh) | [Установка](zsh-gpd-terminal.mb) |
| Fish | [Fish](fish/gpd-terminal.fish) | [Установка](fish-gpd-terminal.mb) |

## Единый интерфейс

Все варианты используют общий визуальный язык GPD: ASCII-логотип, цветные секции и тонкие разделители.
- SYSTEM, PROCESSOR, MEMORY, GRAPHICS, STORAGE, NETWORK.
- LANGUAGES & DEVELOPER TOOLS — отображаются только реально найденные команды.
- GIT ENVIRONMENT — только внутри Git-репозитория.
- fl и fetch повторно выводят полную панель.
- cpu, ram, gpu, disk, net, dev, proc, gstatus, glog, gs, gl, gp, gpush.

## Различия платформ

Сведения зависят от ОС и доступных утилит. Linux использует /proc, sysfs, free, ip и lspci (если установлен). macOS использует sysctl, system_profiler и системные сетевые команды. Необязательные утилиты не вызывают длинный список ошибок — показываются только найденные инструменты.

CMD ограничен возможностями Windows Command Prompt и запускает PowerShell для полной системной панели. Fish использует Bash для общего системного ядра; Bash должен быть установлен.

## Приватность

Конфиги не отправляют телеметрию и не передают сведения о компьютере. Проект не устанавливает пакеты автоматически. Все конфиги доступны как обычный текст.

## Лицензия

MIT — см. [LICENSE](LICENSE).

GERMAN-GPD TERMINAL · Made by German-GPD
