# NikeClone

Учебный нативный iOS-проект по дисциплине «Программная инженерия». Приложение повторяет учебный сценарий Nike: onboarding, каталог, избранное и карточку товара.

Сборка рассчитана на macOS или GitHub Actions. Локальная среда этого репозитория — Ubuntu без Xcode, поэтому успешная компиляция здесь не проверялась.

## Что реализовано

- Splash с анимацией логотипа на Welcome Screen
- Модальная регистрация без отправки данных на сервер
- Collage из отдельных изображений и экран интересов
- `UITabBarController` с вкладками Home, Shop и Favorites
- Общий каталог `ProductListViewController` с рабочей фильтрацией
- Загрузка `products.json` через `URLSession` и `JSONDecoder`
- Асинхронная загрузка фотографий, `NSCache` и индикатор в ячейке
- Избранное в `UserDefaults`
- Карточка товара с миниатюрами и системной кнопкой Back

Bag, Profile, корзина и оплата сознательно не делались.

## Как открыть на macOS

На целевом Mac сейчас нет XcodeGen, его нужно поставить отдельно от Xcode.

1. Установите XcodeGen: `brew install xcodegen`
2. В корне проекта выполните `xcodegen generate`
3. Откройте `NikeClone.xcodeproj`
4. Запустите схему `NikeClone` на симуляторе iPhone с iOS 16+

Команды первой сборки:

```bash
brew install xcodegen
xcodegen generate
xcodebuild -version
xcrun simctl list devices available
xcodebuild \
  -project NikeClone.xcodeproj \
  -scheme NikeClone \
  -destination "generic/platform=iOS Simulator" \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
```

Локальная проверка без Xcode:

```bash
python3 tools/validate_project.py
```

Платный Apple Developer Account не нужен: проект собирается для симулятора без подписи.

## Сеть и GitHub

Основной источник данных — публичный JSON и фотографии. Базовый адрес вынесен в `NikeClone/Networking/AppConfig.swift`:

```swift
static let remoteBaseURLString = "https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/YOUR_REPO/main/server-data"
```

После публикации репозитория замените `YOUR_GITHUB_USERNAME` и `YOUR_REPO` на реальные значения. Пока стоит плейсхолдер, приложение **не считает** загрузку успешной сетевой: оно открывает локальный `NikeClone/Resources/products.json` и показывает красный баннер с объяснением резервного режима.

Файлы для публикации:

- `server-data/products.json`
- `server-data/images/`

Репозиторий сам не публиковался.

## Launch arguments

В схеме Xcode: Product → Scheme → Edit Scheme → Run → Arguments.

- `-ResetOnboarding` — снова показать onboarding
- `-SimulateSlowNetwork` — только в DEBUG добавляет паузу, чтобы увидеть индикаторы загрузки

## Извлечение ресурсов

```bash
python3 tools/extract_assets.py
```

Скрипт использует PyMuPDF и Pillow. Он рендерит PDF, достаёт встроенные изображения, собирает контактный лист и обновляет `Assets.xcassets` и `server-data/images`.

## Документы

- `docs/REQUIREMENTS.md` — требования и источники
- `docs/DEFENSE.md` — ответы для устной защиты
- `docs/TEST_PLAN.md` — ручной план проверки
- `docs/PREBUILD_REPORT.md` — результаты аудита перед сборкой на Mac
