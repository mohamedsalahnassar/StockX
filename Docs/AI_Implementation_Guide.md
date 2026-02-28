# StockX — Real-Time Price Tracker Implementation Plan

This serves as a comprehensive guide for an AI agent to bootstrap or continue development on the StockX Real-Time Price Tracker application.
A modular iOS app built with SwiftUI that displays real-time price updates for 25 stock symbols via WebSocket echo, with sorted feed, symbol details, deep linking, configureable settings, premium UI/UX, and comprehensive Swift Testing coverage.

**Target**: iOS 18.0+ · Swift 6.0 (Strict Concurrency) · Xcode 16.0+

---

## Architecture Overview

```mermaid
graph TD
    subgraph "StockX App Target"
        App["StockXApp"]
        Router["NavigationRouter"]
        Settings["SettingsRouter"]
        DeepLink["DeepLinkHandler"]
    end
    
    subgraph "StockXUI (SPM Library)"
        FeedView["PriceFeedView"]
        RowView["StockRowView"]
        DetailView["SymbolDetailView"]
        StatusView["ConnectionStatusView"]
        SettingsView["SettingsView"]
    end

    subgraph "StockXCore (SPM Library)"
        Models["StockSymbol / PriceUpdate"]
        VM_Feed["PriceFeedViewModel"]
        VM_Detail["SymbolDetailViewModel"]
        Repo["StockRepository"]
    end

    subgraph "StockXNetworking (SPM Library)"
        WSClient["WebSocketClient (protocol)"]
        URLWSClient["URLSessionWebSocketClient"]
        FeedService["PriceFeedService"]
    end

    App --> Router --> FeedView
    App --> Settings --> SettingsView
    FeedView --> VM_Feed
    DetailView --> VM_Detail
    VM_Feed --> FeedService --> WSClient
    URLWSClient -.implements.-> WSClient
    VM_Feed --> Repo
    Repo --> Models
    DeepLink --> Router
```

### SPM Package Structure

```
Packages/
├── StockXCore/
│   ├── Package.swift
│   └── Sources/StockXCore/
│       ├── Models/
│       │   ├── StockSymbol.swift
│       │   └── PriceUpdate.swift
│       ├── Repository/
│       │   ├── StockRepository.swift
│       │   └── StockRepositoryImpl.swift
│       └── ViewModels/
│           ├── PriceFeedViewModel.swift
│           └── SymbolDetailViewModel.swift
│   └── Tests/StockXCoreTests/
│
├── StockXNetworking/
│   ├── Package.swift
│   └── Sources/StockXNetworking/
│       ├── WebSocketClient.swift
│       ├── URLSessionWebSocketClient.swift
│       └── PriceFeedService.swift
│   └── Tests/StockXNetworkingTests/
│
└── StockXUI/
    ├── Package.swift (depends on StockXCore)
    └── Sources/StockXUI/
        ├── Feed/
        │   ├── PriceFeedView.swift
        │   ├── StockRowView.swift
        │   └── ConnectionStatusView.swift
        ├── Detail/
        │   └── SymbolDetailView.swift
        └── Settings/
            └── SettingsView.swift
```

### Key Design & Architecture Decisions

| Decision | Rationale |
|---|---|
| **Premium UI / Liquid Glass** | The application MUST employ a modern, premium, and captivating UI. Avoid clutter. Use frosted glass effects (`.ultraThinMaterial`, `.thinMaterial`), rounded corners (e.g., `16`, `continuous` style), subtle drop shadows, layered typography, and neat/clean layouts that are not excessively colorful. |
| **Interactive Animations** | Explicit requirements for micro-interactions (scale effect on tap), fluid transitions, smooth spring list reordering animations, and green/red price flashes using `withAnimation`. |
| **`@Observable`** over `ObservableObject` | iOS 18+ target; granular property tracking, no `@Published` boilerplate. |
| **Combine for WebSocket Streams**| Native bridging to Combine (`PassthroughSubject`) per challenge requirements. |
| **Protocol-based `WebSocketClient`** | Enables mock injection for unit tests without hitting real WebSockets. |
| **ViewModels own Subscriptions** | Single connection shared between Feed and Detail screens via same `PriceFeedService` instance. Ensure strict `@MainActor` isolation. |
| **`NavigationStack` + `NavigationPath`** | Supports multiple destinations and dynamic deep linking (`stockx://symbol/{TICKER}`). IDs (`String`) must be used for path elements instead of mutable models (`StockSymbol`) to avoid hash instability. |
| **SPM local packages** | Modular architecture; clear dependency boundaries; faster incremental builds. |
| **Settings / Bonus Features** | Dedicated Settings screen accessible from main feed. Bonus items like tests and configurations must be implemented. |

---

## Proposed Implementation Phases

### Phase 1: Foundation & Git Setup

#### [NEW] `.gitignore`

Standard Swift/Xcode `.gitignore` (xcuserdata, DerivedData, build artifacts, `.DS_Store`).

#### [NEW] `Packages/StockXCore/Package.swift`

- Swift tools 6.0, platform: `.iOS(.v18)`
- Library product: `StockXCore`
- Single target + test target

#### [NEW] `Packages/StockXNetworking/Package.swift`

- Depends on `StockXCore` via relative path
- Library product: `StockXNetworking`
- Single target + test target

#### [NEW] `Packages/StockXUI/Package.swift`

- Depends on `StockXCore` via relative path
- Library product: `StockXUI`
- Single target + test target (if needed for snapshot/preview tests)

#### [MODIFY] `StockX.xcodeproj`

- Add all three local packages as dependencies
- Link `StockXCore`, `StockXNetworking`, `StockXUI` to the main app target
- Link `StockXCore` and `StockXNetworking` to test target

---

### Phase 2: Domain Models & Repository

#### [NEW] `StockSymbol.swift` (StockXCore)

```swift
struct StockSymbol: Identifiable, Sendable, Hashable {
    let id: String          // ticker symbol e.g. "AAPL"
    let name: String        // company name
    let description: String // brief description for Detail screen
    var currentPrice: Double
    var previousPrice: Double
    var priceDirection: PriceDirection
}

enum PriceDirection: Sendable { case up, down, unchanged }
```

#### [NEW] `PriceUpdate.swift` (StockXCore)

```swift
struct PriceUpdate: Codable, Sendable {
    let symbol: String
    let price: Double
    let timestamp: Date
}
```

#### [NEW] `StockRepository.swift` (StockXCore)

Protocol + implementation providing the initial list of 25 stock symbols with names and descriptions.

#### [NEW] `StockXCoreTests/StockSymbolTests.swift`

- Test `PriceDirection` computation
- Test `PriceUpdate` encoding/decoding
- Test repository returns 25 symbols

---

### Phase 3: WebSocket Networking Layer

#### [NEW] `WebSocketClient.swift` (StockXNetworking)

```swift
protocol WebSocketClient: Sendable {
    func connect() async throws
    func disconnect() async
    func send(_ message: String) async throws
    var messagePublisher: AnyPublisher<String, Never> { get }
    var connectionStatePublisher: AnyPublisher<ConnectionState, Never> { get }
}

enum ConnectionState: Sendable { case connected, disconnected, connecting }
```

#### [NEW] `URLSessionWebSocketClient.swift` (StockXNetworking)

- Wraps `URLSessionWebSocketTask`
- Bridges received messages to `PassthroughSubject<String, Never>`
- Handles reconnection and state changes
- Uses `AsyncStream` internally, publishes via Combine

#### [NEW] `PriceFeedService.swift` (StockXNetworking)

- Owns the `WebSocketClient` instance
- **Important**: Must avoid `_dispatch_assert_queue_fail` crashes. If sending Combine values across thread boundaries, wrap publishers in `await MainActor.run` or use single-Task serial loops.
- Every `updateInterval` (configurable via settings): generates random prices for all 25 symbols → sends JSON → receives echo → publishes `PriceUpdate`
- Exposes `priceUpdatePublisher: AnyPublisher<PriceUpdate, Never>`
- `start()` / `stop()` controls
- Single shared instance — both screens observe the same feed

#### [NEW] `StockXNetworkingTests/`

- `MockWebSocketClient` conforming to `WebSocketClient` protocol
- Tests for `PriceFeedService`: verify cadence, verify price generation, verify start/stop
- Tests for message encoding/decoding round-trip

---

### Phase 4: ViewModels & State Management

#### [NEW] `PriceFeedViewModel.swift` (StockXCore)

```swift
@Observable
@MainActor
final class PriceFeedViewModel {
    private(set) var symbols: [StockSymbol] = []  // sorted by price desc
    private(set) var connectionState: ConnectionState = .disconnected
    private(set) var isFeedActive = false
    
    func startFeed() async { ... }
    func stopFeed() { ... }
    func toggleFeed() async { ... }
}
```

- Subscribes to `PriceFeedService.priceUpdatePublisher`
- Updates symbol prices and re-sorts on each update smoothly
- Tracks `connectionState` from the service

#### [NEW] `SymbolDetailViewModel.swift` (StockXCore)

```swift
@Observable
@MainActor
final class SymbolDetailViewModel {
    private(set) var symbol: StockSymbol
    
    init(symbol: StockSymbol, feedService: PriceFeedService) { ... }
}
```

- Subscribes to same `PriceFeedService` but filters for selected symbol only
- Updates price + direction in real time

#### [NEW] `StockXCoreTests/ViewModelTests/`

- `PriceFeedViewModelTests`: test sorting, test connection state changes, test start/stop
- `SymbolDetailViewModelTests`: test single-symbol filtering, test price direction

---

### Phase 5: UI Implementation, Premium UX & Settings (Bonus)

#### [NEW] `PriceFeedView.swift` (StockXUI)

- `NavigationStack` with an elegant feed of `StockRowView`
- **Toolbar**: 
  - Left = `ConnectionStatusView`
  - Right = Settings Button (`Image(systemName: "gear")`) and Start/Stop toggle
- Implement **Liquid Glass** overlays for any persistent filter elements or floating overlays.
- `navigationDestination` for `.symbolDetail(String)`

#### [NEW] `StockRowView.swift` (StockXUI)

- Neat layout: Symbol ticker, current price, ↑/↓ indicator with color.
- **Micro-interactions:** Add tap scale effects `.scaleEffect(0.98)`.
- **Premium Element:** Rounded rectangle card shapes, subtle drop shadow, and clean spacing.
- **Price Flash Animation:** Green overlay on increase, red on decrease, fades over 1s. Use `withAnimation` and `phaseAnimator`.

#### [NEW] `ConnectionStatusView.swift` (StockXUI)

- 🟢 / 🔴 circle or pill based on `ConnectionState`
- **Interactive Animation:** Elegant pulse animation when connected, fading cleanly when disconnected.

#### [NEW] `SymbolDetailView.swift` (StockXUI)

- Navigation title = symbol ticker
- Large layered typography for price display with ↑/↓ indicator and color.
- Secondary stylized description text.
- Real-time updates from shared feed.
- Price flash animation matching feed behavior.

#### [NEW] `SettingsView.swift` (StockXUI)

- Premium Form/Grouped List aesthetic.
- Allows user to tweak WebSocket URLs or configure update interval frequencies.

---

### Phase 6: App Shell, Navigation & Deep Linking

#### [MODIFY] `StockXApp.swift`

- Set up `PriceFeedService` and `PriceFeedViewModel` as `@State` shared dependencies
- Configure deep link handling via `.onOpenURL`

#### [MODIFY] `ContentView.swift`

- Implement `NavigationStack` + `NavigationPath` with raw string IDs.
- Route between `PriceFeedView`, `SymbolDetailView`, and `SettingsView`.
- Handle deep link: `stockx://symbol/{symbol}`

#### [MODIFY] `Info.plist` (or project settings)

- Register URL scheme: `stockx`

---

### Phase 7: Polish & Documentation

#### [NEW] `README.md`

- Project overview, architecture diagram, setup instructions.
- Screenshots placeholder
- Tech stack, custom UI/UX features list, deep link usage.

#### Final Polish

- **Strict UI Verification:** Confirm all frosted glass elements, smooth animations, and typography adhere to neat/clean requirements.
- Ensure all file headers have `Created by Mohamed Nassar` format.
- Verify Swift 6 Strict Concurrency warnings are 0.
- Verify tests pass cleanly across all SPM targets.

---

## Verification Plan

### Automated Tests

Each SPM package has its own test target utilizing modern **Swift Testing** (`import Testing`):

| Test Suite | Package | What it covers | Command |
|---|---|---|---|
| `StockSymbolTests` | StockXCore | Model encoding, price direction, hashability | `swift test --package-path Packages/StockXCore` |
| `StockRepositoryTests` | StockXCore | 25 symbols returned, uniqueness, valid data | `swift test --package-path Packages/StockXCore` |
| `PriceFeedViewModelTests` | StockXCore | Sorting, connection state, start/stop, price updates | `swift test --package-path Packages/StockXCore` |
| `SymbolDetailViewModelTests` | StockXCore | Single-symbol filtering, price direction updates | `swift test --package-path Packages/StockXCore` |
| `WebSocketClientTests` | StockXNetworking | Mock connection lifecycle, message send/receive | `swift test --package-path Packages/StockXNetworking` |
| `PriceFeedServiceTests` | StockXNetworking | Price generation, configurable cadence, start/stop, thread-safety | `swift test --package-path Packages/StockXNetworking` |

All tests use `@Test`, `#expect`, `#require`, and parameterized arguments per Swift Testing conventions.

**Run all tests at once from Xcode**:
```
Cmd+U in Xcode (⌘U) with StockX scheme selected
```

### Manual Verification

1. **Build & Run**: Open `StockX.xcodeproj` → select iPhone simulator → Run (⌘R)
2. **Feed Screen UI**: Verify 25 stocks listed cleanly without disjointed bold colors. Verify animations (pulse, flash) feel native and premium.
3. **Sorting**: Verify prices update and dynamically re-sort using soft, spring animations.
4. **Settings Screen**: Tap settings gear icon, modify a preference (like update frequency), and verify the feature updates live.
5. **Connection Indicator**: Verify visually appealing status pulse appears when feed is active, turns off when stopped.
6. **Price Flash**: Verify green flash on price increase, red flash on price decrease.
7. **Detail Screen**: Tap any stock row (check scale micro-interaction) → verify detail screen shows correct symbol with layered typography scaling.
8. **Deep Link**: In Safari, open `stockx://symbol/AAPL` → verify app transitions beautifully to AAPL detail screen.
9. **Dark Mode**: Toggle Appearance in Settings → verify adaptive layout, contrasting frosted glass styling, and semantic colors transition perfectly.
