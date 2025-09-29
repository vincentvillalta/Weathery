# Weathery

A modern iOS weather app built with SwiftUI showcasing a redux architecture patterns and best practices. This project demonstrates my approach to building scalable, maintainable mobile applications using Redux-inspired state management and clean architecture principles.

## Features

- **Real-time Weather Data**: Fetches current weather and forecasts using multiple weather services
- **Location Search**: Smart location search with autocomplete and historical tracking
- **Service Switching**: Toggle between OpenWeatherMap and Apple WeatherKit services seamlessly
- **Adaptive UI**: Dynamic theming based on selected weather service
- **Tab Navigation**: Clean tabbed interface with Weather and Settings sections
- **Centralized Navigation**: Tab state managed through Redux architecture
- **Error Handling**: Comprehensive error states with retry mechanisms
- **Accessibility**: Full VoiceOver support and dynamic type scaling
- **Testing**: Unit tests and UI tests with high coverage

## Architecture

This app implements a **Redux-inspired unidirectional data flow** architecture with modern Swift concurrency, designed for scalability and maintainability.

### Key Components

- **Redux State Management**: Centralized state with pure reducers and middleware
- **AsyncViewModel Pattern**: Custom base class for handling async operations and state binding
- **Tab Navigation**: Centralized tab state management through Redux
- **Service Layer**: Protocol-based services with dependency injection
- **Network Layer**: Robust HTTP client with retry logic, throttling, and error handling
- **Modular Design**: Feature-based modules with clear separation of concerns

### Technology Stack

- **SwiftUI** - Declarative UI framework
- **Swift 6.0** - Latest Swift with strict concurrency
- **Combine** - Reactive programming for state observation
- **URLSession** - Native networking with async/await
- **SwiftTesting** - Modern testing framework

## Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 17.0+
- Valid API keys for weather services

### Setup

1. Clone the repository:
```bash
git clone https://github.com/vincentvillalta/Weathery.git
cd Weathery
```

2. Open the project:
```bash
open Weathery/Weathery.xcodeproj
```

3. Configure API keys in `Constants.swift`:
```swift
static let openWeatherMapAPIKey = "your_openweathermap_key"
```

4. Build and run the project (⌘+R)

### API Keys

Get your free API keys from:
- [OpenWeatherMap](https://openweathermap.org/api)

## Project Structure

```
Weathery/
├── WeatheryApp.swift             # App entry point with DI setup
├── ContentView.swift             # Main view composition with TabView
├── Shared/                       # Core architecture & utilities
│   ├── AsyncViewModel.swift      # Base ViewModel with Redux integration
│   ├── DI/ServiceContainer.swift # Simple dependency container
│   ├── Extensions/               # Swift extensions
│   ├── Theme/                    # UI theming system
│   └── ViewModifiers/            # Reusable SwiftUI modifiers
├── Services/                     # Global services layer
│   ├── Location/                 # Geocoding and location services
│   ├── Network/                  # HTTP client implementation
│   └── Weather/                  # Weather API services
└── Modules/                      # Feature modules
    ├── Application/              # Core application logic
    │   ├── AppError.swift        # Application error handling
    │   └── State/                # Redux store, actions, reducers
    ├── Navigation/               # Navigation state management
    │   ├── State/                # Navigation Redux components
    │   ├── View/                 # Navigation UI components
    │   └── ViewModel/            # Navigation view models
    ├── Weather/                  # Weather feature module
    │   ├── Models/               # Weather data models
    │   ├── State/                # Weather Redux components
    │   ├── View/                 # Weather UI components
    │   │   └── SubViews/         # Weather sub-components
    │   └── ViewModel/            # Weather view models
    └── Settings/                 # Settings feature module
        ├── View/                 # Settings UI components
        └── ViewModel/            # Settings view models
```

## Design Decisions

### Redux Architecture Choice

I chose Redux over MVVM for several reasons:

1. **Predictable State Flow**: Unidirectional data flow makes debugging easier
2. **Testability**: Pure reducers are highly testable
3. **Scalability**: Easily composable for larger feature sets
4. **Time Travel Debugging**: State changes are traceable
5. **Shared State**: Multiple views can observe the same state slice (Settings and home subscribed to the selected service)

### AsyncViewModel Pattern

Custom base class that:
- Automatically manages SwiftUI lifecycle
- Handles async task cleanup
- Provides Redux integration hooks
- Ensures thread-safe state updates

### Service Architecture

- **Protocol-first design** for testability
- **Factory pattern** for service creation
- **Dependency injection** through ServiceContainer
- **Network abstraction** with retry logic and throttling

### Error Handling Strategy

- **Typed errors** with specific cases
- **Graceful degradation** with fallback states
- **User-friendly messages** with retry options
- **Comprehensive logging** for debugging

## Testing Strategy

### Unit Tests
- **Reducer testing**: Verify state transitions
- **Service testing**: Mock network calls
- **ViewModel testing**: Test business logic



https://github.com/user-attachments/assets/7d7ea8ed-f52f-4411-b8e0-91f70b5b56b1


