<div align="center">
  <img src="StockX/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="StockX Logo" width="128" style="border-radius: 28px;">
  
  # StockX: Real-Time Price Tracker
  
  **A high-performance, purely Swift-driven iOS application showcasing state-of-the-art architecture, strict concurrency, and premium fluid UI aesthetics.**
</div>

---

## 🏗 Modular SPM Architecture

StockX abolishes the legacy monolithic Xcode target structure in favor of a strictly isolated, multi-package **Swift Package Manager (SPM)** architecture. This guarantees zero domain bleed, blazingly fast incremental builds, and enforcing unidirectional dependency flow.

```mermaid
graph TD;
    subgraph Xcode Application Target
        A[StockX Shell] --> B(StockXUI);
        A --> C(StockXNetworking);
        A --> D(StockXCore);
    end

    subgraph Swift Packages
        B[StockXUI<br>Pure SwiftUI & Views] --> D(StockXCore);
        C[StockXNetworking<br>WebSockets & API] --> D;
        D[StockXCore<br>Domain, Models, ViewModels]
    end

    classDef core fill:#e2e8f0,stroke:#64748b,stroke-width:2px,color:#0f172a;
    classDef networking fill:#dbeafe,stroke:#3b82f6,stroke-width:2px,color:#1e3a8a;
    classDef ui fill:#fce7f3,stroke:#ec4899,stroke-width:2px,color:#831843;
    classDef app fill:#dcfce7,stroke:#22c55e,stroke-width:2px,color:#14532d;

    class A app;
    class B ui;
    class C networking;
    class D core;
```

---

## ⚡️ Technical Highlights

### **1. Swift 6 & Strict Concurrency**
- Designed completely around **Swift 6 Strict Concurrency** rules without relying on legacy `@unchecked Sendable` escapes.
- ViewModels are strongly isolated to the `@MainActor`.
- Protocol-driven `WebSocketClient` and `PriceUpdate` payload entities are strictly `@Sendable` to safely transverse execution contexts spanning background networking layers and UI rendering boundaries.

### **2. iOS 18 Native "Liquid Glass" Visuals**
- **Zero Storyboards**: The app branding features a natively wired `UILaunchScreen` utilizing pure `.xcassets` (`LaunchBackground` Colorset and `SplashLogo` Imageset).
- **Hero Transitions**: Leverages the brand-new iOS 18 `.navigationTransition(.zoom)` combined with `.matchedTransitionSource(id:in:)` to deliver stunning, seamless spatial scaling when tapping a stock row to enter its detail view.
- **Phase Animators**: Real-time list rows flash green (Up) and red (Down) using dynamic `.phaseAnimator()` loops that trigger exclusively when prices delta.

### **3. Localization & String Catalogs**
- Built entirely on semantic keys utilizing Xcode 15+ **`Localizable.xcstrings`** String Catalogs.
- 100% of the UI (including deep financial market terminology schemas and dynamic variables) is strictly typed and natively supports precise **English** and **Arabic** translations dynamically across Right-to-Left formatting.

### **4. Bulletproof Testing Coverage (>80%)**
- Fully migrated to **Swift Testing** (the modern successor to `XCTest`).
- Test suites cover `PriceFeedViewModel` state intents, `DefaultStockRepository` caching, and `@MainActor` thread safety.
- **XCUITest Automation**: Includes a robust UI test runner simulating complete user flows (launch, navigating the feed, asserting localized sheet elements independently of the active runtime schema via strict `.accessibilityIdentifier` protocols).

---

## 📱 Features

- **Live WebSocket Ticker**: Real-time multiplexed price emulation streaming 25 dynamic equity pairs.
- **Dynamic Connection Resilience**: The `PriceFeedService` automatically monitors, throttles, and broadcasts connection states (Connected, Reconnecting, Disconnected).
- **Deep Linking Engine**: Trigger the app from any browser using iOS URL schemes. 
  - Test it: `xcrun simctl openurl booted "stockx://symbol/NVDA"`
- **Configurable Pulse Engine**: Real-time telemetry sliders located in Settings allow the user to throttle or accelerate global payload emission intervals on the fly.

---

## 🛠 Getting Started

1. Open `StockX.xcodeproj` in **Xcode 16+**.
2. Select the **iPhone (iOS 18.0+)** Simulator.
3. Hit `Cmd + R` to Build & Run.
4. Hit `Cmd + U` to execute the comprehensive Swift Test coverage suite!

---
<div align="center">
  <i>Developed as a showcase of modern iOS Engineering, clean architectural domain splitting, and relentless UI polish.</i> 🚀
</div>
