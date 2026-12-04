# GERMAN-GPD TERMINAL

**Красивое оформление и полезная информация прямо в твоём терминале.**

Главная версия проекта — **GERMAN-GPD TERMINAL 4.2 для Windows PowerShell 5.1+**. Это подробная Fastfetch-inspired панель с цветным логотипом, системной информацией, железом, BIOS, мониторами, накопителями, сетью, Git, IDE, процессами и содержимым текущей папки, каталогом установленных приложений, проверкой системы и быстрыми командами. Отдельные конфиги также доступны для CMD, Bash, Zsh и Fish.

**Не нужно уметь программировать.** Выбери свой терминал, открой инструкцию и просто скопируй готовый текст.

## Сначала открой сайт

### [ОТКРЫТЬ GERMAN-GPD TERMINAL](https://german-gpd.github.io/gpd-terminal/)

На сайте можно:
1. Выбрать свой терминал.
2. Нажать **COPY CONFIG** — готовые настройки скопируются.
3. Открыть инструкцию **HOW TO INSTALL**.
4. Выполнить шаги из инструкции.

## Какой вариант выбрать?

| Если ты открываешь... | Выбирай | Инструкция |
|---|---|---|
| Windows PowerShell | PowerShell | [powershell-gpd-terminal.mb](powershell-gpd-terminal.mb) |
| Командную строку Windows | CMD | [cmd-gpd-terminal.mb](cmd-gpd-terminal.mb) |
| Терминал Linux / WSL с Bash | Bash | [bash-gpd-terminal.mb](bash-gpd-terminal.mb) |
| Терминал macOS / Linux с Zsh | Zsh | [zsh-gpd-terminal.mb](zsh-gpd-terminal.mb) |
| Терминал Fish | Fish | [fish-gpd-terminal.mb](fish-gpd-terminal.mb) |

**Не знаешь, что у тебя?** Если ты пользуешься Windows и обычно вводишь команды в синем/чёрном окне Windows PowerShell или в терминале VS Code с PowerShell, выбирай PowerShell. Не вставляй конфиг от одной оболочки в другую.

## Самая простая установка: PowerShell

1. Открой PowerShell.
2. Введи команду и нажми Enter:

   `notepad $PROFILE`

3. Если Блокнот спросит создать файл — согласись.
4. В Блокноте нажми **Ctrl+A**, затем **Backspace**. Это удалит старое содержимое профиля.
5. Вернись на [сайт проекта](https://german-gpd.github.io/gpd-terminal/), выбери **PowerShell** и нажми **COPY CONFIG**.
6. Вернись в Блокнот и нажми **Ctrl+V**.
7. Нажми **Ctrl+S**, закрой Блокнот.
8. Закрой PowerShell и открой его заново.

Готово. При запуске появится GERMAN-GPD TERMINAL.

> Важно: Ctrl+A и удаление старого текста заменяют весь PowerShell-профиль. Если там есть нужные тебе настройки, сначала сохрани их в отдельный файл. Если хочешь не заменять старые настройки, просто вставь конфиг в конец файла.

Подробная версия: [инструкция PowerShell](powershell-gpd-terminal.mb).

## Установка в других терминалах

Для каждой оболочки есть отдельная инструкция. Открой только ту, которая соответствует твоему терминалу:

- [CMD — Windows Command Prompt](cmd-gpd-terminal.mb)
- [Bash](bash-gpd-terminal.mb)
- [Zsh](zsh-gpd-terminal.mb)
- [Fish](fish-gpd-terminal.mb)

Внутри каждой инструкции есть понятные шаги и ссылка на правильный конфиг. Для CMD предусмотрено сохранение в отдельный файл `.cmd`, потому что у CMD нет такого же профиля, как у PowerShell.

## Что добавляет конфиг?

- Информацию о системе и компьютере.
- Данные о процессоре, памяти и дисках там, где оболочка позволяет их получить.
- Обнаружение установленных инструментов: Git, Python, Node.js и других.
- Полезные короткие команды для работы с Git.
- Единый зелёный стиль GERMAN-GPD.

Набор данных зависит от операционной системы и выбранного терминала. Например, версия CMD показывает меньше сведений, чем PowerShell.

## GERMAN-GPD TERMINAL 4.2 — PowerShell

PowerShell 4.2 расширяет панель и добавляет:

- **SYSTEM:** ОС, компьютер, пользователь, оболочка, версия, архитектура, uptime и текущий путь.
- **HARDWARE:** CPU, GPU, RAM и экран, если сведения доступны.
- **STORAGE:** диски и свободное место.
- **NETWORK:** IPv4 и сетевой адаптер, если доступны.
- **DEVELOPMENT:** распознавание CLI-инструментов и языков: Python, Java, C/C++, C#, JavaScript/TypeScript, PHP, Go, Rust, Ruby, Kotlin, Swift, Dart, Lua, базы данных, сборщики и DevOps-инструменты.
- **IDE & EDITORS:** отдельное обнаружение VS Code, Visual Studio, JetBrains IDE, Android Studio, Cursor, Sublime Text и других редакторов.
- **PROJECT TECH:** определение HTML, CSS, JS/TS, React, Vue, Svelte, Python, Java, C/C++, C#, Rust, Go, PHP, Docker и других технологий по файлам текущей папки.
- **INSTALLED APPS:** список программ из реестра Windows и пакетов Microsoft Store; `[CLI]` отмечает обнаруженную команду, доступную прямо из терминала.
- **EXTRA HARDWARE:** физические диски, сетевые адаптеры и скорость соединения, MAC, батарея и файл подкачки.
- **SYSTEM CHECK:** быстрая проверка Git, winget, интернета и служб Windows.
- **FAST COMMANDS:** `fl` повторно выводит полную стартовую панель; `speedtest`, `apps`, `doctor`, `wifi`, `services`, `startup`, `envs`, `ports`, `flushdns` и другие команды.
- **GIT:** текущая ветка и чистота рабочей папки.

Speedtest использует установленный Ookla CLI, если он доступен; иначе запускает тест через Cloudflare. Результат зависит от маршрута, Wi-Fi и нагрузки сервера.

## Безопасность

- Конфиг — обычный текстовый файл. Его можно открыть и прочитать до установки.
- Проект не отправляет данные о компьютере, не использует телеметрию и не устанавливает программы.
- Не требует запускать терминал от имени администратора.
- Не вставляй конфиг от неизвестного источника. Используй файлы из этого репозитория.

## Файлы проекта

- [PowerShell](powershell/gpd-terminal.ps1)
- [CMD](cmd/gpd-terminal.cmd)
- [Bash](bash/gpd-terminal.bash)
- [Zsh](zsh/gpd-terminal.zsh)
- [Fish](fish/gpd-terminal.fish)
- [Все инструкции](#установка-в-других-терминалах)

## Лицензия

MIT. Подробнее — в файле [LICENSE](LICENSE).

---

**GERMAN-GPD TERMINAL** · Made by German-GPD
