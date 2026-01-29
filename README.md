# Eluvio Media Wallet for TVOS
Eluvio Media Wallet on Apple TV

For a detailed walkthrough of customizing and running this app in single property mode,
[Go to Customize.md](Customize.md)

## Architecture Overview

This project follows a **Clean Architecture** pattern with service-oriented design, separating concerns into distinct layers for better maintainability, testability, and scalability.

### Project Structure

```
EluvioWalletTVOS/
├── Data/
│   ├── Cache/              # Reactive caching layer
│   │   ├── ReactiveCacheManager.swift   # Generic cache with Combine publishers
│   │   └── StoreHelper.swift            # observeAndFetch pattern helper
│   ├── Stores/             # Data stores (single source of truth)
│   │   ├── BaseStore.swift              # Base class for stores
│   │   ├── MediaPropertyStore.swift     # Media properties cache & observation
│   │   ├── ContentStore.swift           # NFTs & media content cache
│   │   └── AuthStore.swift              # Authentication state management
│   ├── Services/           # Business logic services
│   │   ├── NetworkService.swift         # Network configuration & endpoints
│   │   ├── AuthenticationService.swift  # Login, tokens, device flow
│   │   ├── MediaPropertyService.swift   # Media property fetching
│   │   ├── NFTService.swift             # NFT operations & parsing
│   │   ├── MediaPlaybackService.swift   # Playout options, HLS URLs
│   │   ├── MintingService.swift         # Minting, offers, pack operations
│   │   ├── PermissionService.swift      # Permission resolution
│   │   ├── ContentObjectService.swift   # Content object metadata
│   │   ├── MarketplaceService.swift     # Marketplace operations
│   │   ├── UserProgressService.swift    # User viewing progress
│   │   └── ServiceContainer.swift       # Dependency injection
│   └── Repositories/       # Data persistence layer (future)
├── Domain/
│   ├── Entities/           # Business models (future)
│   └── UseCases/           # Application use cases (future)
├── EluvioAPI/
│   ├── Fabric.swift        # Legacy monolithic API (deprecated)
│   ├── FabricRefactored.swift  # Refactored facade delegating to services
│   └── EluvioAPI.swift     # Main API entry point
├── Models/                 # Data models
├── Views/                  # Main view components
├── SharedViews/            # Reusable UI components
├── ViewModels/             # View models (MVVM pattern)
│   └── ReactiveViewModelBase.swift  # Base class for reactive ViewModels
└── Test/
    └── PreviewData.swift   # Sample data for SwiftUI previews
```

### Architecture Layers

#### 1. Data Layer (`Data/`)
Contains services that handle data operations, network calls, and business logic.

- **NetworkService**: Manages network configuration, endpoints, and connectivity
- **AuthenticationService**: Handles user authentication, token management, and device code flow
- **MediaPropertyService**: Fetches and caches media properties, pages, and sections
- **NFTService**: Parses and manages NFT data
- **MediaPlaybackService**: Handles media playout options and HLS URL generation
- **MintingService**: Manages NFT minting, offers, and pack operations
- **PermissionService**: Resolves content permissions and authorization
- **ContentObjectService**: Fetches content object metadata
- **MarketplaceService**: Handles marketplace operations
- **UserProgressService**: Persists user viewing progress

#### 2. Domain Layer (`Domain/`)
Contains business entities and use cases. This layer is framework-agnostic and contains pure business logic.

#### 3. Presentation Layer
- **Views/**: Main screens and view controllers
- **SharedViews/**: Reusable UI components (MediaCard, QRView, BackButton, etc.)
- **ViewModels/**: View models following MVVM pattern

### Dependency Injection

The `ServiceContainer` class provides centralized dependency injection:

```swift
// Access services through the container
let container = ServiceContainer.shared
container.configure(network: networkConfig, authorityUrl: authUrl, staticToken: token)

// Services automatically share configuration
let authService = container.authenticationService
let mediaService = container.mediaPropertyService
```

### SwiftUI Previews

All UI components support SwiftUI Previews through:

1. **Initializers that accept state**: Components accept data through initializers rather than relying on environment objects
2. **PreviewData.swift**: Provides sample data for previews without network dependencies
3. **Optional callbacks**: Components like `QRView` accept optional `onBack` closures for preview isolation

Example:
```swift
#Preview("Media Card - Video") {
    MediaCard(
        display: .video,
        image: "https://picsum.photos/400/225",
        isFocused: true,
        title: "Sample Video",
        subtitle: "Episode 1"
    )
}
```

### Migration from Monolithic Architecture

The original `Fabric.swift` was a monolithic class (~2,800 lines). It has been refactored into:

1. **Specialized Services**: Each service handles a specific domain
2. **FabricRefactored.swift**: A facade that maintains backward compatibility while delegating to services
3. **ServiceContainer**: Coordinates service initialization and configuration

The original `Fabric.swift` is preserved for reference but should be considered deprecated.

### Key Design Decisions

1. **Protocol-Oriented Design**: Services can be easily mocked for testing
2. **Backward Compatibility**: `FabricRefactored` maintains the same public API
3. **Singleton Services**: Services are singletons accessed through `ServiceContainer`
4. **Observable State**: Uses `@Published` properties for reactive updates
5. **Preview Support**: All components are previewable in isolation

## Reactive Caching Architecture

This project implements a **reactive caching pattern** similar to the Android TV counterpart, where:
- **UI observes the cache, not network calls directly**
- **Network calls save to cache, which triggers UI updates**
- **Data flows: Network → Cache → UI**

### Data Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Network   │ ──> │   Stores    │ ──> │ ViewModels  │ ──> │     UI      │
│    (API)    │     │  (Cache)    │     │ (Observe)   │     │  (SwiftUI)  │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
                           ↑                    │
                           └────────────────────┘
                              Triggers refresh
```

### Key Components

#### Cache Layer (`Data/Cache/`)
- **ReactiveCacheManager**: Generic cache with Combine publishers for observation
- **StoreHelper**: Implements the `observeAndFetch` pattern

#### Store Layer (`Data/Stores/`)
- **MediaPropertyStore**: Caches and observes media properties, pages, sections
- **ContentStore**: Caches and observes NFTs, media items, viewing progress
- **AuthStore**: Manages authentication state reactively
- **StoreContainer**: Singleton container for all stores (like Hilt on Android)

### The `observeAndFetch` Pattern

This is the core pattern that combines local cache with network fetching:

```swift
// 1. UI subscribes to a store
stores.mediaPropertyStore
    .observeProperties(forceRefresh: false)
    .sink { properties in
        // 2. Immediately receives cached data (if any)
        // 3. Store automatically fetches from network if cache is empty
        // 4. When network data arrives, cache updates, triggering this again
        self.properties = properties
    }
    .store(in: &cancellables)
```

### Usage Example

```swift
// ViewModel observes the store
class MediaPropertiesReactiveViewModel: ReactiveViewModelBase {
    @Published var properties: [MediaProperty] = []

    override func setupSubscriptions() {
        // Observe properties - returns cached immediately, fetches if needed
        stores.mediaPropertyStore
            .observeProperties(forceRefresh: false)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] properties in
                self?.properties = properties
            }
            .store(in: &cancellables)
    }

    func refresh() {
        // Force a network refresh
        stores.mediaPropertyStore
            .observeProperties(forceRefresh: true)
            .sink { [weak self] in self?.properties = $0 }
            .store(in: &cancellables)
    }
}
```

### Benefits

1. **Instant UI**: Cached data displayed immediately
2. **Offline Support**: App works with cached data when offline
3. **Single Source of Truth**: All data comes from stores
4. **Automatic Updates**: Cache changes trigger UI updates
5. **Reduced Network Calls**: Smart caching avoids redundant fetches
6. **Testability**: Stores can be mocked for testing

### Related Projects

This architecture is aligned with the [elv-wallet-android](https://github.com/eluv-io/elv-wallet-android) project, which uses a similar clean architecture approach with:
- MVVM pattern
- Dependency injection (Dagger/Hilt on Android, StoreContainer on tvOS)
- Reactive caching (RxJava + Realm on Android, Combine + FileManager on tvOS)
- Separate data/domain/presentation layers
