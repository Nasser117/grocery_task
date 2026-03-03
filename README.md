# Rightware Grocery — Flutter Technical Task

A Flutter application that displays a list of grocery stores fetched from a live API, built as part of the Rightware technical interview process.

---

## Features (Track B)

- **Shop List** — Displays all shops with cover photo, name, description, delivery time, minimum order, location, and an Open/Closed badge.
- **Favorites** — Heart icon on each card; favorites are persisted locally via `SharedPreferences` and survive app restarts.
- **Filter Toggle** — Switch between "All" and "Favorites" views using a segmented button in the app bar.
- **Shop Details Bottom Sheet** — Tap any card to open a draggable bottom sheet showing all available fields: contact numbers, delivery regions, payment methods, badge, category, Arabic name, and owner info.
- **Share Button** — Share a shop's name, location, and contact numbers via the native share sheet.
- **Pull to Refresh** — Swipe down to reload the shop list.
- **Error & Empty States** — Graceful handling of network failures, empty lists, and empty favorites.

---

## Architecture

```
lib/
├── core/
│   ├── constants/        # ApiConstants (base URL, --dart-define key)
│   └── error/            # Failure & Exception domain classes
├── data/
│   ├── models/           # Shop — fromJson with all fields
│   ├── datasources/      # ShopRemoteDataSource (Dio)
│   └── repositories/     # ShopRepository (abstract) + ShopRepositoryImpl
├── logic/
│   └── shop_bloc/        # ShopBloc, ShopEvent, ShopState
└── presentation/
    ├── screens/          # ShopListScreen
    └── widgets/          # ShopCard, ShopDetailsSheet
```

**State Management:** BLoC (`flutter_bloc`) with a clean separation of UI, state, and data layers.

**Error Handling:** Exceptions thrown in the data layer (`DioException`, `ServerException`) are caught in the repository and re-thrown as typed `Failure` objects (`NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`, `UnknownFailure`). The BLoC catches these and emits a `ShopStatus.failure` state with a user-friendly message.

---

## Security

The `secretKey` is **never hardcoded** in source code and must **never be committed** to version control.

It is injected at build/run time via `--dart-define`:

```bash
flutter run --dart-define=SECRET_KEY=your_secret_key_here
```

A `.env.example` template is provided for reference. Add the actual `.env` file to `.gitignore`.

---

## Running the App

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- A physical device or emulator

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/your-username/rightware-grocery.git
cd rightware-grocery

# 2. Install dependencies
flutter pub get

# 3. Run with the secret key injected
flutter run --dart-define=SECRET_KEY=your_secret_key_here
```

### Building a Release APK

```bash
flutter build apk --dart-define=SECRET_KEY=your_secret_key_here
```

The APK will be output to `build/app/outputs/flutter-apk/app-release.apk`.

---

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_bloc` | ^8.1.0 | State management |
| `dio` | ^5.4.0 | HTTP client |
| `shared_preferences` | ^2.2.0 | Local persistence for favorites |
| `share_plus` | ^7.2.0 | Native share sheet |
| `equatable` | ^2.0.5 | Value equality for BLoC states/events |
| `cached_network_image` | ^3.3.0 | Efficient image loading with caching |

---

## Trade-offs & Assumptions

- **ID handling:** The API returns a MongoDB `_id` string. The `Shop` model stores it as a `String` directly, which ensures favorites persistence via `SharedPreferences` is stable across app restarts.
- **Bottom sheet fields:** All extra fields (`contactInfo`, `categoryType`, `badgeTag`, `deliveryRegions`, `paymentMethods`, `ownerFullName`, Arabic name) are parsed from the real API response. Fields absent from the response are not rendered — no placeholder data is shown.
- **Currency:** Extracted from `minimumOrder.currency`; falls back to `"S.P"` if absent.
- **No router:** Given the single-screen scope, `showModalBottomSheet` was used directly. A production app would use `go_router`.
- **No DI framework:** Dependencies are wired manually in `main.dart`. A production app would use `get_it` or similar.

---

## Configuration Template

See `.env.example` for the expected environment variable. Do not commit a populated `.env` file.

```
SECRET_KEY=your_secret_key_here
```