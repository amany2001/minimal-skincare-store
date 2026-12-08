<div align="center">

<img src="assets/icon/minimal_logo.png" alt="Minimal logo" width="96" />

# Minimal — Skincare E-Commerce App

A bilingual (English / Arabic) Flutter shopping app for a skincare store, powered by the **Souqna** e-commerce REST API.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)
![GetX](https://img.shields.io/badge/State-GetX-8A2BE2)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-3DDC84)
![i18n](https://img.shields.io/badge/i18n-EN%20%7C%20AR%20(RTL)-7A2338)

![Minimal app cover](portfolio/mockups/01-cover.png)

</div>

## Overview

Minimal lets customers discover skincare products, build a cart, apply discount coupons, check out and track their orders — in English or Arabic with a full right-to-left layout. All content (products, categories, banners, orders) is served live by the Souqna platform API; the app keeps no hard-coded catalog.

> **Status:** demo version, ready for presentation. Tested end to end on a physical Android device in both languages.

🎬 **Demo video:** [`portfolio/minimal-demo.mp4`](portfolio/minimal-demo.mp4) (1 min walkthrough)

## Features

| Area | What it does |
|---|---|
| **Home** | Promotional banners (linked to products or categories), categories, featured products |
| **Catalog** | 7 skincare categories, search with recent searches, filters (category, price, in stock) and sorting, pagination |
| **Product** | Image gallery, price and sale price, brand, size, skin types, ratings and reviews |
| **Favorites** | Save products to a wishlist (synced with the account) |
| **Cart** | Quantity control, discount coupons, live totals |
| **Checkout** | Delivery details with validation, cash on delivery or demo card payment |
| **Orders** | Order history, status timeline (pending → delivered), cancellation |
| **Account** | Sign up, log in, edit profile, sign out |
| **Language** | English and Arabic, switchable in the app, right-to-left layout, Arabic plural forms |

## Screenshots

| Home | Categories | Product | Cart |
|---|---|---|---|
| ![Home](screenshots/en/01-home.png) | ![Categories](screenshots/en/03-categories.png) | ![Product](screenshots/en/07-product-details.png) | ![Cart](screenshots/en/13-cart-summary.png) |

| Checkout | Order placed | Order tracking | Arabic (RTL) |
|---|---|---|---|
| ![Checkout](screenshots/en/14-checkout.png) | ![Order placed](screenshots/en/16-order-success.png) | ![Tracking](screenshots/en/17-order-tracking.png) | ![Arabic home](screenshots/ar/01-home.png) |

Full sets: [`screenshots/en`](screenshots/en) · [`screenshots/ar`](screenshots/ar) · presentation mockups: [`portfolio/mockups`](portfolio/mockups).

<details>
<summary><b>More mockups</b></summary>

![Discover](portfolio/mockups/02-discover.png)
![Product](portfolio/mockups/03-product.png)
![Cart & checkout](portfolio/mockups/04-cart-checkout.png)
![Orders](portfolio/mockups/05-orders.png)
![Bilingual](portfolio/mockups/06-bilingual.png)
![Project overview](portfolio/mockups/07-project-overview.png)

</details>

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter, Dart 3 |
| State, navigation, i18n | [GetX](https://pub.dev/packages/get) |
| Networking | [`http`](https://pub.dev/packages/http) against a JSON REST API |
| Local storage | [GetStorage](https://pub.dev/packages/get_storage) (auth token, language, recent searches) |
| Responsive UI | [flutter_screenutil](https://pub.dev/packages/flutter_screenutil) + custom `Responsive` helpers |
| Images | [cached_network_image](https://pub.dev/packages/cached_network_image) |
| Formatting | [intl](https://pub.dev/packages/intl) (locale-aware dates, money, plurals) |
| Font | IBM Plex Sans Arabic |
| API docs & testing | Postman |

## Architecture

```
UI (screen/ + widget/)
   │  Obx / GetBuilder
   ▼
GetX controllers (getx_controller/)  ──►  ApiSettings (api/)  ──►  Souqna REST API
   │                                         one place for URLs + headers
   ▼                                         (Accept-Language, Bearer token)
Models (models/)  ◄── JSON envelope { success, message, data, meta }
   │
   ▼
UserGetStorage (preferences/)  — token, user, language, recent searches
```

- One permanent controller per feature, registered in `InitialBinding` (`lib/main.dart`).
- All request headers are built by `ApiSettings.headers()`; `Accept-Language` follows the app locale so server content comes back translated.
- No hard-coded UI text: every string is a translation key in `lib/translations/`.

## Project structure

```
lib/
  main.dart            App entry: bindings, theme, translations, locale
  api/                 Endpoint URLs and shared request headers
  getx_controller/     One controller per feature (home, products, cart, orders, favorites, auth, language, ...)
  models/              JSON → Dart models
  preferences/         Local storage (token, user, language, recent searches)
  screen/              Splash, auth, bottom-nav tabs, product, checkout, orders, settings
  translations/        English and Arabic strings
  utils/               Colors and theme, formatting helpers, responsive helpers
  widget/              Shared widgets (product card, price, states, language sheet, ...)
test/                  Model and layout tests with JSON fixtures
screenshots/           App screenshots (en, ar)
portfolio/             Mockups, their HTML source and the demo video
```

## API

All data comes from the Souqna REST API for the store `minima`:

```
https://souqna.toldpath.com/api/v1/stores/minima
```

| Group | Endpoints |
|---|---|
| Store | `GET /` · `GET /home` · `GET /categories` |
| Products | `GET /products` (search, category, featured, in stock, price range, sort, pagination) · `GET /products/{id}` |
| Reviews | `GET /products/{id}/reviews` · `POST /products/{id}/reviews` |
| Auth | `POST /auth/register` · `POST /auth/login` · `POST /auth/logout` · `GET /auth/me` · `PUT /auth/profile` |
| Cart | `GET /cart` · `POST /cart/items` · `PATCH/DELETE /cart/items/{id}` · `POST/DELETE /cart/coupon` |
| Checkout & orders | `POST /checkout` · `GET /orders` · `GET /orders/{id}` · `POST /orders/{id}/cancel` |
| Favorites | `GET /favorites` · `POST /favorites/{id}` (toggle) |

Responses use the envelope `{ success, message, data, meta }`; errors return `{ success: false, message, error: { code, details } }`. Customer requests are authenticated with a Bearer token returned at login — no API keys are stored in the app.

## Getting started

**Requirements:** Flutter SDK (Dart 3.12 or newer) and an Android device/emulator or iOS simulator.

```bash
git clone <this-repo-url>
cd souqna_anaqa_students
flutter pub get
flutter run
```

Create an account from the app's sign-up screen to try the cart, checkout and orders.

### Useful commands

```bash
flutter analyze                    # static analysis
flutter test                       # unit and widget tests
flutter build apk --release        # Android release build
dart run flutter_launcher_icons    # regenerate the app icon
```

> **Release signing:** the Android release build currently uses the debug keys. To publish, create your own keystore and a `android/key.properties` file — both are git-ignored and must never be committed.

## Localization

All UI text lives in `lib/translations/` (`en.dart`, `ar.dart`). English is the default; the language is changed from the **Account** tab and saved on the device. The Arabic UI uses a right-to-left layout, proper Arabic plural forms, Western digits for prices and dates, and keeps English product names laid out correctly inside Arabic screens.

To add a string: add the same key to both files and use `'key'.tr` (or `'key'.trParams({...})`).
