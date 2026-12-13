# PantryPal

**PantryPal** is an offline-first Flutter pantry and expiration tracker designed to help households organize kitchen stock, monitor freshness and expiry timelines, attach gallery photos to food items, and keep pantry records encrypted locally on the device [cite: 46, 50].

## Overview

PantryPal stores pantry items locally using an AES-256 encrypted Hive box (`hive_ce`) paired with encryption key management via `flutter_secure_storage`, allowing users to track groceries and perishables without relying on remote servers [cite: 46, 50]. Items are automatically categorized by freshness (**Fresh**, **Expiring Soon** within 7 days, or **Expired**) and sorted by soonest expiration date [cite: 50].

## Screenshots

Replace the image paths below with your actual screenshots (for example, inside a `docs/screenshots/` folder in your repository):

| Dashboard | Categories |
| :---: | :---: |
| ![Pantry Dashboard](screenshots/dashboard_page.png) | ![Food Categories Grid](screenshots/categories_page.png) |

| Add Item | Item Details |
|:------------------------------------------------------:|:--------------------------------------------------:|
| ![Add or Edit Food Item](screenshots/add_item_page.png) | ![Food Item Details](screenshots/item_details.png) |

## Key Features

- **Expiration & Freshness Status:** Automatically classifies items into **Fresh**, **Expiring Soon** (within 7 days), and **Expired**, ordered with the soonest expiration dates first [cite: 50].
- **Dashboard Metrics & Filtering:** Interactive overview cards and filter chips for searching by item name, filtering by food category, and toggling expiration status [cite: 50, 55, 57].
- **Categories Grid & Dedicated Category Views:** Browse food categories in a responsive grid with live item counts, then open any category to search and filter items by freshness or expiry status [cite: 50, 53, 54].
- **Gallery Photo Uploads & Full CRUD:** Pick food photos from the device gallery, add or edit quantities, units, expiration dates, and notes, and delete items with local photo cleanup [cite: 47, 50].
- **Local Encrypted Persistence:** Persists pantry records in an AES-256 encrypted Hive box (`hive_ce`) with keys managed via `flutter_secure_storage` [cite: 46, 50].

## Project Architecture

```text
lib/
├── app.dart
├── main.dart
├── core/
│   ├── constants/
│   │   └── pantry_constants.dart
│   ├── theme/
│   │   └── pantry_theme.dart
│   ├── utils/
│   │   └── expiration_utils.dart
│   └── widgets/
│       └── pantry_status_badge.dart
└── features/
    └── pantry/
        ├── data/
        │   ├── datasources/
        │   │   └── pantry_local_datasource.dart
        │   ├── models/
        │   │   └── food_item_model.dart
        │   └── repositories/
        │       └── pantry_repository_impl.dart
        ├── domain/
        │   └── repositories/
        │       └── pantry_repository.dart
        └── presentation/
            ├── cubit/
            │   ├── pantry_cubit.dart
            │   └── pantry_state.dart
            ├── pages/
            │   ├── categories_grid_page.dart
            │   ├── category_items_page.dart
            │   ├── food_item_detail_page.dart
            │   ├── food_item_form_page.dart
            │   └── pantry_dashboard_page.dart
            └── widgets/
                ├── filter_bar_section.dart
                ├── food_item_card.dart
                ├── food_photo_thumbnail.dart
                ├── pantry_empty_state.dart
                └── summary_metrics_grid.dart
```[cite: 46, 50]

## Dependencies

Ensure your `pubspec.yaml` includes the required packages:

```yaml
dependencies:
  flutter:
    sdk: flutter
  equatable: ^2.0.7
  flutter_bloc: ^9.0.0
  flutter_secure_storage: ^9.2.4
  hive_ce: ^2.6.0
  image_picker: ^1.2.1
  intl: ^0.19.0
  path_provider: ^2.1.5
  uuid: ^4.5.1
```[cite: 50]

## Setup & Running Locally

1. Clone the repository and open the Flutter project root.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Format code and run static analysis:
   ```bash
   dart format .
   flutter analyze
   ```
4. Run the app on a connected device or emulator:
   ```bash
   flutter run
   ```

