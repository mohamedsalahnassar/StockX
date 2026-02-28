# StockX - Real-Time Price Tracker

StockX is a beautifully designed, real-time stock price tracking application built for iOS 18+ and macOS 15+. It connects to a simulated WebSocket feed to display live, reactive price updates using an immersive 'Liquid Glass' UI aesthetic.

## Architecture & Tech Stack

This project was built adhering to strict modern Swift practices:
- **Swift 6 & Strict Concurrency**: Fully annotated with `@MainActor`, `@Sendable`, and structured concurrency to eliminate data races.
- **SwiftPM Modularization**: The codebase is split into three strictly layered Swift Packages (`StockXCore`, `StockXNetworking`, `StockXUI`) isolating domain logic, networking, and presentation.
- **State Management**: Built primarily around the new `@Observable` macro and unidirectional Data Flow principles. 
- **Networking framework**: Uses `URLSessionWebSocketTask` alongside `Combine` to act as a reactive data pipeline for view models.
- **Testing**: Incorporates the new `Swift Testing` framework with comprehensive tests for Models, Services, and ViewModels.

## Features

- **Live Ticker Feed**: Real-time simulated price updates mimicking a live exchange feed using Postman Echo.
- **Fluid UI & Animations**: Spring-based list sorting and phase-animated background flashes on price ticks (green for up, red for down).
- **Symbol Detail View**: Deep dive into individual equity data.
- **Deep Linking**: Trigger the app from any browser using `stockx://symbol/{TICKER}` (e.g., `stockx://symbol/AAPL`).
- **Configurable Settings**: Tweak the simulated socket update interval from the internal settings page.

## Getting Started

1. Open `StockX.xcodeproj` in Xcode 16+.
2. Ensure you have the iOS 18.0+ Simulator selected.
3. Build & Run (`Cmd + R`).

To test deep linking on the simulator:
`xcrun simctl openurl booted "stockx://symbol/NVDA"`

## Module Structure

- **StockXApp**: The thin application shell that composes the modules and orchestrates the navigation stack.
- **StockXUI**: A pure SwiftUI package containing `PriceFeedView`, `StockRowView`, `SymbolDetailView`, and `SettingsView`.
- **StockXNetworking**: Owns the active `WebSocketClient` connections and background service tasks.
- **StockXCore**: Centralized Domain entities (`StockSymbol`), ViewModels, and the `StockRepository`.

## Testing

Run tests by targeting the individual SPM packages or by using the Xcode Test Navigator (`Cmd + U`).
Tests run cleanly in under 1 second with no asynchronous wait flakiness thanks to dependency injection.

---
*Developed as part of an iOS Engineering Challenge focusing on architecture, concurrency, and UI/UX polish.*
