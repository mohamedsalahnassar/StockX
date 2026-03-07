//
//  PriceFeedViewModel.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Combine
import Foundation
import Observation

/// The view model backing the main feed screen.
///
/// **Architecture — two structures, one batch pipeline:**
///
///   1. `symbolsMap: [String: StockSymbol]` — the dictionary that is the single source of
///      truth for all symbol data. Every price mutation is an O(1) keyed write.
///      Also backs the public `symbol(for:)` O(1) accessor used by navigation.
///
///   2. `symbols: [StockSymbol]` — the sorted display array consumed by SwiftUI's `ForEach`.
///      It is rebuilt **at most once per collect window**, not once per incoming event.
///
/// **Why batching matters (the emit pattern):**
///
///   `PriceFeedService` generates one `PriceUpdate` per symbol (n = 25) and sends them
///   **individually** over the WebSocket. The echo server reflects each back separately,
///   so the ViewModel receives 25 rapid-fire events per update interval.
///
///   Without batching: up to 25 sort passes + 25 `@Observable` notifications → 25
///   SwiftUI renders per window.
///
///   With batching (`.collect(.byTimeOrCount(…, 0.1s, 25))`):
///     • All 25 mutations applied in one loop → 25 × O(1) = O(n) total dict writes
///     • One full sort of n elements → O(n log n) exactly once per window
///     • One `symbols` assignment → one `@Observable` notification → one SwiftUI render
///
///   Net result per update interval: O(n) mutations + O(n log n) sort + 1 render,
///   versus the unbatched O(n) × (O(log n) search + possible O(n) shift) + n renders.
@MainActor
@Observable
public final class PriceFeedViewModel {

    // MARK: - Public state

    /// Sorted display array for SwiftUI's `ForEach`. Descending by `currentPrice`.
    public private(set) var symbols: [StockSymbol] = []
    public private(set) var connectionState: ConnectionState = .disconnected
    public private(set) var isFeedActive = false

    // MARK: - Private state

    /// Primary O(1) store — maps symbol ID → StockSymbol.
    private var symbolsMap: [String: StockSymbol] = [:]

    private let pricePublisher: AnyPublisher<PriceUpdate, Never>
    private let connectionStatePublisher: AnyPublisher<ConnectionState, Never>
    private var cancellables = Set<AnyCancellable>()
    private let startAction: () -> Void
    private let stopAction: () -> Void

    // MARK: - Init

    public init(
        initialSymbols: [StockSymbol],
        pricePublisher: AnyPublisher<PriceUpdate, Never>,
        connectionStatePublisher: AnyPublisher<ConnectionState, Never>,
        startAction: @escaping () -> Void,
        stopAction: @escaping () -> Void
    ) {
        self.pricePublisher = pricePublisher
        self.connectionStatePublisher = connectionStatePublisher
        self.startAction = startAction
        self.stopAction = stopAction

        // Build the dictionary and the initial sorted array in one pass.
        var map = [String: StockSymbol](minimumCapacity: initialSymbols.count)
        for symbol in initialSymbols { map[symbol.id] = symbol }
        symbolsMap = map
        symbols = initialSymbols.sorted { $0.currentPrice > $1.currentPrice }

        setupBindings()
    }

    // MARK: - O(1) Public Accessor

    /// Returns the symbol for a given ID in **O(1)** time.
    /// Use this instead of scanning `symbols` with `first(where:)`.
    public func symbol(for id: String) -> StockSymbol? {
        symbolsMap[id]
    }

    // MARK: - Bindings

    private func setupBindings() {
        connectionStatePublisher
            .sink { [weak self] state in
                guard let self else { return }
                connectionState = state
                if state == .disconnected { isFeedActive = false }
            }
            .store(in: &cancellables)

        // Collect rapid-fire individual PriceUpdate events into a window.
        //
        // .byTimeOrCount fires whichever comes first:
        //   • After 100 ms  — catches any stragglers if the burst is smaller than maxCount
        //   • After 25 items — fires immediately when a full symbol burst lands (n = 25)
        //
        // This collapses 25 individual sort+render cycles into one per update interval.
        pricePublisher
            .collect(.byTimeOrCount(RunLoop.main, .milliseconds(100), 25))
            .sink { [weak self] batch in
                self?.handlePriceUpdates(batch)
            }
            .store(in: &cancellables)
    }

    // MARK: - Batch price update handler (hot path)

    /// Applies a batch of price updates in one pass, then sorts once.
    ///
    /// Complexity per batch:
    ///   - O(k) mutations in `symbolsMap` where k = batch size (each mutation is O(1))
    ///   - O(n log n) single sort of all n symbols after mutations are applied
    ///   - 1 `@Observable` notification → 1 SwiftUI render
    func handlePriceUpdates(_ batch: [PriceUpdate]) {
        guard !batch.isEmpty else { return }

        var didChange = false

        for update in batch {
            // O(1) — skip unknown symbols.
            guard symbolsMap[update.symbol] != nil else { continue }

            // O(1) — skip no-op updates (same price).
            guard symbolsMap[update.symbol]!.currentPrice != update.price else { continue }

            // O(1) — mutate the dictionary entry.
            symbolsMap[update.symbol]?.updatePrice(update.price)
            didChange = true
        }

        // Only rebuild the display array if something actually changed.
        // One O(n log n) sort for the entire batch — regardless of batch size.
        if didChange {
            symbols = symbolsMap.values.sorted { $0.currentPrice > $1.currentPrice }
        }
    }

    // MARK: - Intents

    public func toggleFeed() { isFeedActive ? stopFeed() : startFeed() }

    public func startFeed() {
        guard !isFeedActive else { return }
        isFeedActive = true
        startAction()
    }

    public func stopFeed() {
        guard isFeedActive else { return }
        isFeedActive = false
        stopAction()
    }
}
