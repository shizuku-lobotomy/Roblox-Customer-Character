# Roblox Customer

**English**

Roblox Customer is a Windows application for creating and customizing R6 and R15 non-player characters (NPCs) in Roblox Studio. Design characters for a wide range of roles by selecting a body type, skin tone and face, then combining compatible clothing, hairstyles and accessories from Roblox Marketplace.

Paste item links to build an outfit, preview the character in Studio and add the finished model directly to your scene. Item availability and compatibility depend on Roblox and the selected rig. The interface supports English and Russian, with English selected on first launch.

**Русский**

Roblox Customer — приложение для Windows, которое позволяет создавать и настраивать неигровых персонажей (NPC) форматов R6 и R15 в Roblox Studio. Для каждой роли можно разработать индивидуальный образ, выбрав телосложение, оттенок кожи и лицо, а затем подобрав одежду, причёску и аксессуары из каталога Roblox Marketplace.

Чтобы собрать комплект, вставьте ссылки на предметы. Готовую модель можно предварительно просмотреть в Studio и добавить прямо в сцену. Выбор предметов зависит от их доступности в Roblox и совместимости с выбранным типом модели. Интерфейс доступен на английском и русском языках. При первом запуске выбран английский язык.

## Download from the console / Скачать через консоль

Open a terminal in the folder where you want to save the project. With [Git](https://git-scm.com/downloads/win) installed, run the command below to download the repository.

Открой терминал в папке, куда хочешь скачать проект. Если установлен [Git](https://git-scm.com/downloads/win), выполни команду ниже, чтобы скачать репозиторий.

~~~powershell
git clone https://github.com/shizuku-lobotomy/Roblox-Customer-Character.git
~~~

Open the downloaded folder and run **Roblox-Builder.cmd** with Node.js 22 or later installed. You can also [download the ZIP without Git](https://github.com/shizuku-lobotomy/Roblox-Customer-Character/releases/latest).

В скачанной папке запусти **Roblox-Builder.cmd**. Для запуска нужен Node.js 22 или новее. Можно также [скачать ZIP без Git](https://github.com/shizuku-lobotomy/Roblox-Customer-Character/releases/latest).

## Запуск

1. Установи [Node.js LTS](https://nodejs.org/) версии 22 или новее и [Roblox Studio](https://create.roblox.com/). Пакеты npm не нужны.
2. Запусти `Roblox-Builder.cmd` из папки проекта. Локальный сервер откроет [конструктор](http://127.0.0.1:18762/). Оставь его работающим.
3. Открой карту в Studio в режиме редактирования. Если NPC Preview уже установлен, переходи к настройке персонажа.
4. Для нового компьютера создай временный Script в пустой карте, замени его содержимое текстом `NPC-Preview.plugin.lua` и сохрани через контекстное меню **Save as Local Plugin** под именем **NPC Preview**. Удали временный скрипт из карты и перезапусти Studio. Перед установкой проверь исходный код плагина. Локальные плагины запускаются во всех открываемых картах.
5. Если Studio запросит разрешение на локальное соединение с localhost, оно нужно для обмена данными с конструктором.

## Использование

Укажи имя, риг, тело и цвет кожи. Вставь полные ссылки Roblox. Для дополнительных предметов используй «Авто» или укажи тип вручную. В R15 пустое поле лица даёт Faceless. Набор головы загружает только динамическую голову.

Выбери карту, нажми «Предпросмотр в Studio» и проверь внешность. Для добавления NPC наведи камеру на нужную поверхность и нажми «Создать персонажа». В Studio можно отменить создание через Ctrl+Z. Сохрани карту самостоятельно.

Над Lua-скриптом справа находятся кнопка Instructions («Инструкции») и переключатель Language («Язык»). Выбор языка сохраняется в браузере. Без сервера можно открыть `roblox-character-builder.html` и экспортировать Lua для ручного запуска. Палитры для локального файла и веб-страницы хранятся отдельно.

## Как это работает

Сервер `builder.cjs` слушает только локальный адрес на порту 18762. Для автоопределения типов он запрашивает сведения о предметах по ID у Roblox. Плагин получает параметры модели в JSON и самостоятельно собирает её. Имя NPC, настройки и ссылки не отправляются на GitHub. Сервер хранит текущую заявку в памяти. Запускай на доверенном компьютере.
