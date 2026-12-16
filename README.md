# MOZA Paddock for macOS

Нативный менеджер Assetto Corsa и драйверный мост MOZA R5 для macOS. SwiftUI, Swift, C и Python; без kext.

## Возможности

- Выбор машины, скина, трассы, конфигурации, сетапа и режима заезда.
- Назначение кнопок, живые оси MOZA R5, угол поворота и сила FFB.
- Пресеты, история сессий и рекорды отдельно для каждой конфигурации.
- Установка автомобилей и трасс из ZIP/7z/RAR или папок с резервными копиями.
- Отдельное окно игры на внешнем мониторе во весь экран.

Доступны CrossOver и независимая бесплатная среда Wine с отдельным prefix. Установка Wine и перенос Steam доступны на вкладке «Запуск»; [устройство и ограничения](docs/standalone-runtime.md). На M3 Pro проверены вход в Steam, загрузка Mercedes GT3 / Spa, окно 1920×1080 на внешнем экране и передача ввода/FFB через мост R5. Пользователь подтвердил изображение, руль, педали, лепестки и отдачу. Совместимость других машин/модов проверяется отдельно. Нужна купленная Windows-версия Assetto Corsa в Steam. Игра, Steam, Wine и пользовательские данные в репозиторий не входят.

## Быстрый старт

Требования: Apple Silicon Mac, macOS 13+, Rosetta 2, Xcode Command Line Tools и Homebrew LLVM/LLD для Windows-моста. Для игры нужны купленная Windows-версия Assetto Corsa в Steam, готовая папка Windows Steam с установленной игрой, внешний монитор и MOZA R5.

```sh
git clone https://github.com/ARCshekin/moza-paddock.git
cd moza-paddock
brew install llvm lld
./Scripts/make-paddock-app.sh release --without-server
open build/MozaPaddock.app
```

Скрипт сам собирает Swift-приложение и Windows-мост. Флаг `--without-server` означает только сборку: Wine, Steam, игра и сервер не скачиваются и не изменяются. Среду запуска настройте после открытия приложения во вкладке «Настройки → Запуск».

Первый GitHub Release распространяется как исходный код для локальной сборки. Готового notarized `.app` пока нет. Собранное приложение имеет ad-hoc подпись и использует абсолютный путь к checkout: не переносите одну `.app` отдельно и после перемещения репозитория соберите её заново. Полный сценарий, обновление и диагностика описаны в [инструкции по установке](docs/installation.md).

## Разделы проекта

| Каталог | Назначение |
| --- | --- |
| `Sources/Paddock/App`, `Views` | SwiftUI приложение и экраны |
| `Sources/Paddock/Models`, `Services` | Конфигурации, библиотека, запуск и хранение |
| `Sources/MozaKit` | Serial/HID, протокол MOZA, FFB и shared memory |
| `Sources/MozaACBridge` | Нативный процесс игрового моста |
| `Bridge` | Win64 DirectInput DLL и запуск на внешнем мониторе |
| `Scripts` | Сборка, моды, проверки и инструменты запуска |
| `Tests` | Проверки протокола и моста |
| `docs` | Архитектура, установка, разработка и протокол |

[Архитектура](docs/architecture.md) · [Разработка](docs/development.md) · [Протокол MOZA](docs/moza-protocol.md) · [CrossOver](docs/legacy-crossover.md)

## Проверки без игры и оборудования

Полный набор команд приведён в [docs/development.md](docs/development.md). Минимальная проверка приложения:

```sh
swift build -c release
.build/release/MozaPaddock --self-test --without-game
python3 Scripts/check-paddock-mods.py
./Scripts/check-ac-bridge.sh
```

`--self-test` без `--without-game` также проверяет установленную библиотеку. Проверки выше не отправляют команды мотору и не меняют игровые настройки.

## Работа с Git

Новые возможности — через `feat/<name>` от `main`, исправления — через `fix/<name>`. Коммиты: `<type>(<part>): <description>`, например `feat(runtime): add standalone Wine provider`. Включить локальную проверку: `git config core.hooksPath .githooks`. Подробности в [CONTRIBUTING](CONTRIBUTING.md).

## Данные и лицензия

Пресеты и история: `~/Library/Application Support/MozaPaddock/paddock.json`. Игровые настройки: `~/Documents/Assetto Corsa`. Резервные копии модов — `ModBackups` в папке данных приложения. Эти файлы и Steam-учётные данные не публикуются.

MIT для кода проекта; сторонние компоненты имеют собственные лицензии. См. [LICENSE](LICENSE), [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES.md) и лицензию моста в `Bridge`.

### Серверы

Вкладка «Онлайн»: публичный каталог, поиск и страницы, просмотр свободных машин, прямой адрес/ссылка Content Manager и подключение к pickup-серверам через текущую среду Wine. Серверы с CSP поддерживаются, если выбранная игра содержит включённый патч требуемой сборки; бронирование пока не поддерживается. [Подробнее](docs/online.md).

Разделы интерфейса сгруппированы в «Онлайн», «Библиотека» и «Настройки». В «Онлайн» доступны избранные серверы и [мастер домашнего сервера](docs/server-hosting.md). Сравнение с Content Manager / MOZA Pit House и задачи развития: [feature-roadmap](docs/feature-roadmap.md).

Сборка без флага `--without-server` дополнительно устанавливает закреплённый Wine и пытается импортировать Kunos-сервер из локальной Steam-копии игры. Используйте её только после подготовки игры; для обычной первой сборки рекомендован безопасный флаг выше. [Результаты реальных проверок сервера](docs/server-verification.md).
