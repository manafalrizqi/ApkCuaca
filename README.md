# Weather Location Pro

A professional, minimal, and premium weather forecast application built with Flutter using Material 3, Null Safety, and Provider state management. The user interface mimics the elegant design aesthetics of Apple Weather and Google Pixel Weather, featuring glassmorphism, background blurs, dynamic color gradients based on weather conditions, and micro-animations.

---

## Target Platforms

*   **Android** (Minimum API 21, handles fine/coarse GPS location permissions)
*   **Windows** (Desktop sidebar navigation and responsive grids)
*   **Web** (Chrome & Edge responsive grid alignment and layouts)

---

## Technology Stack & Packages

This application utilizes stable packages compatible with the latest Flutter SDK:

*   **`provider`**: Centralized state management for weather data updates and user preferences.
*   **`geolocator`**: Detects GPS coordinate details and handles permissions.
*   **`permission_handler`**: Cross-platform runtime permission request orchestration.
*   **`shared_preferences`**: Offline caching for retrieved weather records and user preferences.
*   **`connectivity_plus`**: Network change listener to gracefully switch between online APIs and offline cached data.
*   **`http`**: Submits network queries to weather endpoints.
*   **`intl`**: Formatting dates and numbers dynamically based on Indonesian/English locale.
*   **`google_fonts`**: Renders clean, modern Poppins typography.
*   **`flutter_animate`**: Drives UI micro-animations and shimmering skeleton loaders.
*   **`lottie`**: Renders high-quality vector loading animations.
*   **`glassmorphism`**: Builds premium translucent glass cards.
*   **`flutter_svg`**: Renders scalable crisp weather illustration vector icons.

---

## API Services

This application does **not** require any API Keys:
1.  **Weather Forecast**: Powered by [Open-Meteo Weather Forecast API](https://open-meteo.com/).
2.  **Reverse Geocoding**: Powered by [OpenStreetMap Nominatim Reverse Geocoding API](https://nominatim.openstreetmap.org/) to translate GPS coordinates into city, province, and country names.

---

## Project Directory Structure

```text
lib/
├── main.dart                 # Application entry point & configuration
├── constants/
│   └── app_constants.dart    # Localization dictionaries & app branding info
├── models/
│   ├── location_data.dart    # Coordinates and geocoded labels mapping
│   └── weather_data.dart     # Weather metrics, hourly and daily data structures
├── services/
│   ├── connectivity_service.dart  # Monitors network online/offline state
│   ├── location_service.dart      # Queries GPS coordinates & exceptions
│   └── weather_service.dart       # Integrates http requests to Open-Meteo & Nominatim
├── repositories/
│   └── weather_repository.dart    # Orchestrates caching to SharedPreferences
├── providers/
│   ├── settings_provider.dart     # Settings preferences manager (theme, unit, lang)
│   └── weather_provider.dart      # Primary weather/GPS fetch lifecycle state
├── themes/
│   └── app_themes.dart       # Material 3 light/dark styles & weather gradients
├── utils/
│   └── weather_helpers.dart  # String formats, compass indicators & clock tickers
├── widgets/
│   ├── glass_card.dart            # Blur backdrop container wrapper
│   ├── custom_nav_bar.dart        # Shell layout responsive nav adaptors
│   ├── weather_info_tile.dart     # Grid stat parameter details
│   ├── skeleton_loading.dart      # Shimmer placeholder UI
│   └── error_state_view.dart      # Reload/error trigger states
└── screens/
    ├── splash/
    │   └── splash_screen.dart     # Animating brand splash and setup
    ├── home/
    │   └── home_screen.dart       # Multi-device adaptive dashboard
    ├── forecast/
    │   └── forecast_screen.dart   # Hourly & daily forecasting panels
    ├── map/
    │   └── map_screen.dart        # GPS radar scanning visualizer
    ├── settings/
    │   └── settings_screen.dart   # Theme, language, unit configurations
    └── about/
        └── about_screen.dart      # Developer info & application descriptors
```

---

## Features

1.  **Dynamic Weather Backgrounds**: The linear gradient backdrop dynamically changes colors based on the current weather condition (Clear Day $\rightarrow$ Bright Blue, Clear Night $\rightarrow$ Navy, Cloudy $\rightarrow$ Grey Blue, Rain $\rightarrow$ Dark Blue, Fog $\rightarrow$ Grey, Thunderstorm $\rightarrow$ Dark Purple).
2.  **Adaptive Responsive Navigation**:
    *   **Mobile**: Bottom navigation bar and vertically stacked full-width glass cards.
    *   **Tablet**: Space-optimized dual columns (Left: primary conditions; Right: forecasts list & parameters).
    *   **Desktop/Windows**: Sidebar navigation drawer panel on the left, multi-column dashboard grid. Window resizing updates card scaling automatically without layouts clipping.
3.  **Localizations**: Switch languages manually in settings between **English** and **Bahasa Indonesia**. Dates, headings, parameters, and weather alerts adapt dynamically.
4.  **Offline Caching & Resilience**:
    *   Saves weather telemetry to SharedPreferences automatically on fetch success.
    *   On startup or refresh, if internet is unavailable, recovers coordinates and forecast figures from local cache and presents an "Offline Cached Data" warning banner.
    *   If no cache is available and offline, displays a beautiful empty state with a "Retry" button.
5.  **Telemetry Data Grid**: Renders individual stats for Humidity, Pressure, Wind Speed, Wind Direction, Visibility, Sunrise, Sunset, Latitude, and Longitude.

---

## Local Compilation & Execution

To compile and launch the application on your computer:

1.  Ensure you have the latest **Flutter SDK** installed and configured on your environment.
2.  Open your terminal inside the project root folder.
3.  Run the dependency resolver:
    ```bash
    flutter pub get
    ```
4.  Launch the app:
    ```bash
    flutter run
    ```
