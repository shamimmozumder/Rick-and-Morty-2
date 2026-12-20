# 🧪 Rick and Morty Character Explorer

A Flutter application that allows users to explore characters from the **Rick and Morty** universe. The application integrates the Rick and Morty REST API and provides character browsing, search, filtering, pagination, detailed information, favorites, and customizable app settings.

Built with **Flutter, Dart, Dio, and Riverpod**, this project follows a structured architecture with separate responsibilities for UI, business logic, and data management.

---

## ✨ Features

### 👥 1. Character Listing
- Fetches characters from the Rick and Morty API.
- Displays character images, names, status, and species.
- Supports both List View and Grid View.
- Uses cached network images for improved image loading performance.

### 📜 2. Infinite Pagination
- Loads characters page by page from the API.
- Automatically requests the next page when users scroll.
- Displays loading indicators while fetching additional data.
- Handles API errors and provides retry functionality.

### 🔍 3. Search Characters
- Search characters by name.
- Uses a debounce mechanism to reduce unnecessary API requests.
- Supports searching together with the status filter.
- Displays an appropriate empty state when no matching character is found.

### 🏷️ 4. Character Status Filter

Users can filter characters by their status:

- 🟢 **Alive:** Displays living characters.
- 🔴 **Dead:** Displays dead characters.
- ⚪ **Unknown:** Displays characters whose status is unknown.
- 📋 **All Characters:** Displays all available characters.

Search and status filtering can be used together.

### 📖 5. Character Details
- Displays detailed information about a selected character.
- Shows character image, name, status, species, and gender.
- Displays origin and current location information.
- Provides access to available episode information.

### ❤️ 6. Favorite Characters
- Add or remove characters from favorites.
- Stores favorite characters locally using SQLite.
- Favorite data remains available after restarting the application.
- Displays saved characters on a separate Favorites screen.
- Allows users to open favorite character details.

### ⚙️ 7. App Settings
- Supports Light Theme, Dark Theme, and System Default Theme.
- Supports List View and Grid View preferences.
- Saves user preferences locally using SharedPreferences.
- Restores saved settings when the application is reopened.

### 🧭 8. Navigation
- Uses GoRouter for application navigation.
- Supports navigation between character list, character details, favorites, and settings screens.

---

## 🛠️ Technologies & Packages

| Technology / Package | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| Dio | REST API communication |
| Riverpod | State management and dependency management |
| infinite_scroll_pagination | Infinite scrolling and pagination |
| Cached Network Image | Image caching and loading |
| SQLite (sqflite) | Local favorite character storage |
| SharedPreferences | Saving application settings |
| GoRouter | Application navigation |
| Path | Database file path management |

---

## 🌐 API Integration

The application uses the official Rick and Morty API.

**Base URL:**

```text
https://rickandmortyapi.com/api/
```

**Character Endpoint:**

```http
GET /character
```

### 📡 API Query Parameters

| Parameter | Description |
|---|---|
| page | Retrieves a specific page of characters |
| name | Searches characters by name |
| status | Filters characters by status |

**Example Requests:**

```text
/api/character?page=1
/api/character?name=Rick
/api/character?status=alive
/api/character?name=Rick&status=alive
```

Dio handles HTTP requests, and the JSON responses are converted into Dart model objects.

---

## 🏗️ Project Architecture

The project is organized into separate folders to keep responsibilities clear and make the code easier to maintain.

```text
lib/
│
├── main.dart
│
├── core/
│   ├── constants/
│   │   └── api_constants.dart
│   │
│   ├── di/
│   │
│   ├── router/
│   │   └── app_router.dart
│   │
│   └── theme/
│
├── models/
│   ├── character_model.dart
│   ├── character_page_model.dart
│   └── app_settings_model.dart
│
├── services/
│   ├── character_api_service.dart
│   ├── database_service.dart
│   └── settings_service.dart
│
├── repositories/
│   ├── character_repository.dart
│   └── favorites_repository.dart
│
├── viewmodels/
│   ├── character_viewmodel.dart
│   ├── favorites_viewmodel.dart
│   └── settings_viewmodel.dart
│
├── views/
│   ├── character_list_screen.dart
│   ├── character_details_screen.dart
│   ├── favorites_screen.dart
│   └── settings_screen.dart
│
└── widgets/
    └── favorite_button.dart
```

### 📂 Folder Responsibilities

| Folder | Responsibility |
|---|---|
| `core` | Application constants, routing, dependency setup, and theme |
| `models` | Data models and JSON conversion |
| `services` | API communication and local storage |
| `repositories` | Data access abstraction |
| `viewmodels` | State management and business logic |
| `views` | Application screens and UI |
| `widgets` | Reusable UI components |

### 🧩 Understanding the Main Components

**Models**
- `character_model.dart`: Represents an individual character.
- `character_page_model.dart`: Represents paginated API responses.
- `app_settings_model.dart`: Represents theme and view preferences.

**Services**
- `character_api_service.dart`: Communicates with the API using Dio.
- `database_service.dart`: Manages SQLite operations.
- `settings_service.dart`: Saves and retrieves application preferences.

**Repositories**
- `character_repository.dart`: Handles character data requests.
- `favorites_repository.dart`: Handles favorite character operations.

**ViewModels**
- `character_viewmodel.dart`: Manages character loading, pagination, search, and status filtering.
- `favorites_viewmodel.dart`: Manages favorite character data.
- `settings_viewmodel.dart`: Manages application settings.

**Views**
- `character_list_screen.dart`: Displays characters in list or grid format.
- `character_details_screen.dart`: Displays character information.
- `favorites_screen.dart`: Displays saved favorites.
- `settings_screen.dart`: Provides application customization options.

**Widgets**
- `favorite_button.dart`: Reusable favorite toggle button.

---

## 🔄 State Management

Riverpod is used to manage application state and provide dependencies.

Its main responsibilities include:

- Managing character list state.
- Handling loading and error states.
- Managing pagination.
- Updating search and status filters.
- Managing favorite character state.
- Managing application settings.

---

## 💾 Local Data Storage

### SQLite
SQLite is used to store favorite characters locally.

Users can:
- Save a character as a favorite.
- Remove a character from favorites.
- Retrieve saved favorite characters.
- Keep favorite data after application restarts.

### SharedPreferences
SharedPreferences is used to persist:
- Selected application theme.
- Selected List/Grid view preference.

---

## 🧭 Application Data Flow

### Character Data Flow

```text
Character List Screen
        ↓
Character ViewModel
        ↓
Character Repository
        ↓
Character API Service
        ↓
Rick and Morty REST API
        ↓
JSON Response
        ↓
Character Models
        ↓
Riverpod State Update
        ↓
Updated UI
```

### Favorite Data Flow

```text
Favorite Button
       ↓
Favorites ViewModel
       ↓
Favorites Repository
       ↓
Database Service
       ↓
SQLite Database
```

---

## 🚀 Installation and Setup

### 📋 Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or a physical Android device

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/shamimmozumder/Rick-and-Morty-2.git
```

### 2️⃣ Navigate to the Project

```bash
cd rickandmorty2
```

### 3️⃣ Install Dependencies

```bash
flutter pub get
```

### 4️⃣ Check Connected Devices

```bash
flutter devices
```

### 5️⃣ Run the Application

```bash
flutter run
```

---

## ⚠️ Error Handling

The API service handles common request errors, including:

- Connection errors.
- Request timeouts.
- Invalid API responses.
- HTTP 404 responses.
- Other API request failures.

The character list also provides loading, error, retry, and empty-result UI states.

---

## 🎯 Learning Objectives

This project was developed to practice and demonstrate:

- Flutter and Dart fundamentals.
- REST API integration using Dio.
- Riverpod state management.
- Service and Repository separation.
- Infinite scrolling and pagination.
- Search and filtering.
- Local data persistence with SQLite.
- Application preferences using SharedPreferences.
- Navigation using GoRouter.
- Reusable Flutter UI components.

---

## 👨‍💻 Developer

**Shamim Mozumder**

- GitHub: [@shamimmozumder](https://github.com/shamimmozumder)
- Repository: [Rick and Morty Character Explorer-2](https://github.com/shamimmozumder/Rick-and-Morty-2)

---

## 📌 Project Information

**Project Name:** Rick and Morty Character Explorer

**Platform:** Flutter / Android

**API:** [Rick and Morty API](https://rickandmortyapi.com/)

**Purpose:** Flutter learning and practical application development.

