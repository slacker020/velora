# VELORA

Нативное музыкальное приложение для iPhone на SwiftUI (Swift 6, iOS 26+), с Liquid Glass, AVFoundation, SwiftData и фоновыми загрузками через URLSession. Дизайн по присланному макету: глубокий тёмный фон, стеклянная навигация, мини-плеер и адаптивная палитра из обложки текущего трека.

## Что реализовано

- **Главная**: недавние треки, рекомендации, популярная музыка, подборки по настроению, плейлисты.
- **Поиск**: единый поиск по нескольким провайдерам (Internet Archive, SoundCloud, Jamendo, Mixcloud), история, подсказки, лучший результат, скачивание в один тап.
- **Загрузка**: фоновая загрузка с прогрессом, пауза, отмена, возобновление, выбор качества, скачивание целых плейлистов, сохранение обложки и метаданных.
- **Плеер**: большая обложка с адаптивным размытым фоном, стеклянные элементы управления, перемотка, повтор, перемешивание, очередь, Dynamic Island, фоновое воспроизведение, AirPlay, свайпы.
- **Медиатека**: скачанные треки, избранное, альбомы, исполнители, создание/редактирование плейлистов, сортировка, статистика прослушивания, офлайн.
- **Настройки**: светлая, тёмная и адаптивная темы, интенсивность стекла, качество, Wi-Fi only, очистка кеша, анимации, эквалайзер, таймер сна.

## Архитектура

- MVVM, Swift Concurrency, SwiftData.
- `MusicProvider` - расширяемая система провайдеров: `InternetArchiveProvider`, `SoundCloudProvider`, `JamendoProvider`, `MixcloudProvider`.
- `PlayerManager` - AVPlayer, очередь, repeat/shuffle, адаптивная палитра.
- `DownloadManager` - URLSession с background identifier, delegate, пауза/возобновление/отмена.
- `AdaptiveColorService` - анализирует обложку и строит палитру для фона, акцентов и стекла.

## Как собрать через GitHub Actions (Windows)

### 1. Подготовка

1. Установите Git для Windows и GitHub CLI (`gh`) - https://cli.github.com
2. Выполните в PowerShell:
   ```powershell
   gh auth login
   git clone <ваш репозиторий>
   cd <репозиторий>
   ```
3. Проверьте, что в корне есть папка `VELORA`, файл `VELORA/project.yml` и `.github/workflows/build-ios.yml`.

### 2. Запуск

```powershell
cd scripts
.\build-and-download.ps1
```

Скрипт запускает workflow `build-ios.yml` на `macos-26`, ждёт завершения и скачивает `VELORA.ipa` в папку `VELORA-ipa`.

### 3. Подпись и установка

1. Скачайте и установите Sideloadly (Windows).
2. Подпишите IPA через Sideloadly, включив опцию «Use custom icon» при необходимости.
3. Подключите iPhone и установите приложение.
4. Разрешите запуск из настроек безопасности iPhone.

## Что проверено и что требует ключей

- ✅ Сборка через XcodeGen + `xcodebuild` Release, arm64, unsigned - по workflow, без локального Xcode.
- ✅ Структура проекта, SwiftData модели, MVVM, AVPlayer, URLSession фоновые загрузки.
- ⚠️ SoundCloud и Jamendo требуют `client_id` - введите свои ключи в `SoundCloudProvider.clientID` и `JamendoProvider.clientID` (бесплатная регистрация). Без ключей поиск вернёт пусто, а не заглушки.
- ⚠️ Internet Archive - публичный, без ключа. Поиск зависит от доступности `https://archive.org/search/api`.
- ⚠️ Mixcloud отдаёт только cloudcast (сеты), прямого `stream_url` в API нет - поэтому загрузка через Mixcloud недоступна, а поиск работает.
- ⚠️ Эквалайзер UI реализован, но фактическая обработка звука требует AVAudioEngine-пайплайна - в текущей реализации настройки сохраняются, звук идёт через AVPlayer.
- ⚠️ Lyrics: отображается только если провайдер вернул текст. Текущие провайдеры не возвращают текст - пустое состояние честное.

## Совместимость

- iPhone 15 Pro Max и другие iPhone с iOS 26+.
- arm64, Release, без подписи - для Sideloadly.
- Liquid Glass: на iOS 26+ используется настоящий API `glassEffect`, на ниже - fallback.

## Как открыть проект локально на macOS

1. Откройте `VELORA/project.yml` в XcodeGen или выполните:
   ```bash
   xcodegen generate --project-name VELORA
   ```
2. Откройте `VELORA/VELORA.xcodeproj`.
3. Установите устройства, выберите Release, и запустите сборку.
