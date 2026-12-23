# VELORA

Нативное музыкальное приложение для iPhone на SwiftUI (iOS 26+, Swift 5 language mode под компилятором Swift 6), с Liquid Glass, AVFoundation, SwiftData и фоновыми загрузками через URLSession. Дизайн: глубокий тёмный фон, стеклянная навигация, мини-плеер и адаптивная палитра из обложки текущего трека.

## Что реализовано

- **Главная**: недавние треки, рекомендации, популярная музыка, подборки по настроению, плейлисты, вход в настройки.
- **Поиск**: единый поиск по нескольким провайдерам (Internet Archive, SoundCloud, Jamendo, Mixcloud), история, лучший результат, скачивание в один тап, прогресс загрузки.
- **Загрузка**: фоновая загрузка с прогрессом, пауза, отмена, возобновление, сохранение файла в Documents/Downloads.
- **Плеер**: большая обложка, стеклянные элементы управления, перемотка, повтор, перемешивание, очередь, Dynamic Island, фоновое воспроизведение, AirPlay, свайп вниз для закрытия.
- **Медиатека**: скачанные треки, избранное, плейлисты, запуск воспроизведения и перемешивание, офлайн.
- **Настройки**: светлая, тёмная и системная темы, интенсивность стекла, качество, Wi-Fi only, очистка кеша, анимации, эквалайзер, таймер сна.

## Архитектура

- MVVM, SwiftData, Swift Concurrency.
- `MusicProvider` - расширяемая система провайдеров: `InternetArchiveProvider`, `SoundCloudProvider`, `JamendoProvider`, `MixcloudProvider`.
- `PlayerManager` - AVPlayer, очередь, repeat/shuffle, адаптивная палитра, Now Playing.
- `DownloadManager` - URLSession с background identifier, delegate, пауза/возобновление/отмена.
- `AdaptiveColorService` - анализирует обложку и строит палитру для фона, акцентов и стекла.

## Как собрать через GitHub Actions (Windows)

### 1. Подготовка

1. Установите Git для Windows и GitHub CLI (`gh`) - https://cli.github.com
2. Выполните в PowerShell:
   ```powershell
   gh auth login
   git clone https://github.com/slacker020/velora.git
   cd velora
   ```
3. В корне есть папка `VELORA`, файл `VELORA/project.yml` и `.github/workflows/build-ios.yml`.

### 2. Запуск

```powershell
cd scripts
.\build-and-download.ps1
```

Скрипт запускает workflow `build-ios.yml` на `macos-15-intel` (Xcode 26.3, установка XcodeGen из релиза), ждёт завершения, автоматически перезапускает сборку, если GitHub не выделил macOS-раннер, и скачивает `VELORA.ipa` в папку `VELORA-ipa`.

### 3. Подпись и установка

1. Скачайте и установите Sideloadly (Windows).
2. Подпишите IPA через Sideloadly.
3. Подключите iPhone и установите приложение.
4. При необходимости разрешите запуск из настроек безопасности iPhone.

## Что проверено и что требует ключей

- ✅ Сборка через XcodeGen + `xcodebuild` Release, arm64, unsigned без локального Xcode.
- ✅ `Info.plist`, `Assets.xcassets` (AppIcon 1024, AccentColor), SwiftData модели, MVVM, AVPlayer, URLSession фоновые загрузки.
- ⚠️ SoundCloud и Jamendo требуют `client_id` - введите свои ключи в `SoundCloudProvider.clientID` и `JamendoProvider.clientID` (бесплатная регистрация). Без ключей поиск вернёт пусто, а не заглушки.
- ⚠️ Internet Archive и Mixcloud работают без ключа; выдача зависит от доступности их публичных API.
- ⚠️ Mixcloud отдаёт только cloudcast (сеты), прямого `stream_url` в API нет - поэтому загрузка через Mixcloud недоступна, а поиск работает.
- ⚠️ Эквалайзер UI реализован, но фактическая обработка звука требует AVAudioEngine-пайплайна - в текущей реализации настройки сохраняются, звук идёт через AVPlayer.
- ⚠️ Lyrics: отображается только если провайдер вернул текст. Текущие провайдеры не возвращают текст.

## Совместимость

- iPhone с iOS 26+.
- arm64, Release, без подписи - для Sideloadly.
- Liquid Glass: на iOS 26+ используется настоящий API `glassEffect`, на ниже - fallback.

## Как открыть проект локально на macOS

1. Установите XcodeGen: `brew install xcodegen`
2. Выполните:
   ```bash
   cd VELORA
   xcodegen generate
   ```
3. Откройте `VELORA/VELORA.xcodeproj`, выберите свою команду подписи, устройство и запустите сборку.
