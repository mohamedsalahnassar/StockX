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
/// It observes the shared networking service and provides bound `StockSymbol` updates via `@Observable`.
///
/// **Performance design:**
/// - `symbolsMap` — a `[String: StockSymbol]` dictionary is the primary store, giving O(1) lookup
///   and O(1) mutation by symbol ID. It is the single source of truth for each symbol's data.
/// - `symbols` — a sorted `[StockSymbol]` array derived from `symbolsMap` for SwiftUI's `ForEach`.
///   It is rebuilt after every price update using a binary-search insertion so that no full O(n log n)
///   sort is required: the updated element is removed from its old sorted position and re-inserted at
///   the correct position in O(log n) comparisons (O(n) shifts in the worst case due to array memory,
///   but n ≤ 25 makes this negligible and avoids repeated full-sort overhead).
@MainActor
@Observable
public final class PriceFeedViewModel {
    
    // MARK: - Public state

    /// Sorted display array for SwiftUI's ForEach to render. Descending by `currentPrice`.
    public private(set) var symbols: [StockSymbol] = []
    public private(set) var connectionState: ConnectionState = .disconnected
    public private(set) var isFeedActive = false

    // MARK: - Private state

    /// Primary O(1) store — maps symbol ID → StockSymbol.
    private var symbolsMap: [String: StockSymbol] = [:]

    // Abstracted networking dependencies injected as Combine publishers.
    private let pricePublisher: AnyPublisher<PriceUpdate, Never>
    private let connectionStatePublisher: AnyPublisher<ConnectionState, Never>

    private var cancellables = Set<AnyCancellable>()

    // Callbacks for the UI to trigger Networking layer actions.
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

        // Build the O(1) map and the initial sorted display array in one pass.
        var map = [String: StockSymbol](minimumCapacity: initialSymbols.count)
        for symbol in initialSymbols {
            map[symbol.id] = symbol
        }
        self.symbolsMap = map
        self.symbols = initialSymbols.sorted { $0.currentPrice > $1.currentPrice }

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
                self.connectionState = state
                // Keep the toggle synced with the underlying socket state.
                if state == .disconnected {
                    self.isFeedActive = false
                }
            }
            .store(in: &cancellables)

        pricePublisher
            .sink { [weak self] update in
                guard let self else { return }
                self.handlePriceUpdate(update)
            }
            .store(in: &cancellables)
    }

    // MARK: - Price Update (hot path)

    private func handlePriceUpdate(_ update: PriceUpdate) {
        // O(1) — guard: skip unknown symbols immediately without touching the array.
        guard symbolsMap[update.symbol] != nil else { return }

        // O(1) — mutate the struct value in the dictionary.
        symbolsMap[update.symbol]?.updatePrice(update.price)

        guard let updated = symbolsMap[update.symbol] else { return }

        // O(log n) remove + O(log n) insert via binary-search sorted insertion,
        // instead of O(n log n) full-array sort every tick.
        updateSortedArray(with: updated)
    }

    /// Removes the old entry from the sorted display array and re-inserts the updated one
    /// at the correct position using binary search — O(log n) comparisons, O(n) shifts.
    private func updateSortedArray(with updated: StockSymbol) {
        // Remove the stale entry in one pass (O(n) linear scan of ≤25 elements).
        if let oldIndex = symbols.firstIndex(where: { $0.id == updated.id }) {
            symbols.remove(at: oldIndex)
        }
        // Binary-search insertion into the sorted array — O(log n).
        let insertionIndex = sortedInsertionIndex(for: updated.currentPrice)
        symbols.insert(updated, at: insertionIndex)
    }

    /// Returns the index at which `price` should be inserted to maintain descending order.
    private func sortedInsertionIndex(for price: Double) -> Int {
        var low = 0
        var high = symbols.count
        while low < high {
            let mid = (low + high) / 2
            if symbols[mid].currentPrice > price {
                low = mid + 1
            } else {
                high = mid
            }
        }
        return low
    }

    // MARK: - Intents

    public func toggleFeed() {
        if isFeedActive {
            stopFeed()
        } else {
            startFeed()
        }
    }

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
