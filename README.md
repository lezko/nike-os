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
python3 tools/static_check.py
python3 tools/validate_catalog.py
```

Платный Apple Developer Account не нужен: проект собирается для симулятора без подписи.

## Сеть и GitHub

Основной источник данных — публичный репозиторий `lezko/nike-os`, ветка `master`.

Базовый адрес задан в `NikeClone/Networking/AppConfig.swift`:

```swift
static let remoteBaseURLString = "https://raw.githubusercontent.com/lezko/nike-os/master/server-data"
```

Из него собираются рабочие URL:

- JSON: `https://raw.githubusercontent.com/lezko/nike-os/master/server-data/products.json`
- фото: `https://raw.githubusercontent.com/lezko/nike-os/master/server-data/images/<имя>.png`

В `products.json` пути относительные, например `images/product_nike_elite_pro_backpack.png`. `AppConfig.resolvedRemoteURL(from:)` добавляет их к базовому адресу.

`ProductManager` загружает JSON через `URLSession` и разбирает его `JSONDecoder`. `ImageLoader` скачивает фотографии асинхронно, показывает индикатор и кладёт результат в `NSCache`.

Если сеть недоступна или JSON не читается, приложение открывает локальный `NikeClone/Resources/products.json` и показывает красный баннер с причиной fallback. Баннер скрывается только после успешной удалённой загрузки.

Проверка remote-режима:

1. Запустите приложение на симуляторе с доступом в интернет.
2. Пройдите onboarding или используйте уже сохранённый флаг.
3. На Home не должно быть красного баннера fallback.
4. Карточки должны показать фотографии товаров.
5. Для проверки индикаторов добавьте DEBUG launch argument `-SimulateSlowNetwork`.
6. Чтобы проверить fallback, отключите сеть у симулятора или Mac и перезапустите приложение: должен появиться баннер с причиной ошибки.

Файлы каталога в репозитории:

- `server-data/products.json`
- `server-data/images/`

## Каталог и недостающие поля макетов

Локальный `NikeClone/Resources/products.json` и `server-data/products.json` синхронизированы. У каждого товара есть имя, описание, цена, категория, пол и изображение.

Часть карточек в исходных PDF обрезана, поэтому недостающие поля восстановлены так:

Проверено по макетам и фото:
- `Nike Dri-FIT Miler`: имя, `3 Colours` и `US$85` есть на `18.pdf`. Описание `Women's Running Tank` взято по фотографии майки, потому что подпись на макете обрезана.
- `Nike Sportswear Club`: имя есть на `18.pdf`. Описание `Pullover Hoodie` взято по фото оранжевого худи.
- `Nike Air Force 1 '07`: имя есть на `15.pdf`.
- `Jordan Air`: на фото рюкзак с логотипом Jumpman и надписью AIR.
- `Nike Heritage` Cross-Body Bag: на фото чёрная сумка Nike Heritage с ремнём.

Демонстрационные данные, которых нет на исходных макетах:
- `Jordan Air` / `Backpack` / `US$45`
- `Nike Heritage` / `Cross-Body Bag` / `US$27`
- `Nike Sportswear Club` / `US$55.97`
- `Nike Air Force 1 '07` / `Shoes` / `US$115`
- Kids: `Nike Kids Shoes` `US$42`, `Nike Kids Velcro Shoes` `US$38`, `Nike Air Max 90` `US$70`, `Jordan Kids Shoes` `US$55`

Эти демонстрационные цены и описания нужны только для учебного каталога. Их нельзя считать ценами с Figma или текущими ценами Nike.com.

Пока обновлённый `server-data` не опубликован в GitHub, симулятор с сетью продолжит получать старый удалённый JSON.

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
- `tools/validate_catalog.py` — повторяемые проверки фильтров, пола, коллекций и JSON
- `docs/KIDS_DEMO_CATALOG.md` — демонстрационный набор Kids, которого не было в исходных макетах
- `docs/ASSET_CREDITS.md` — авторы дополнительных фотографий Kids
