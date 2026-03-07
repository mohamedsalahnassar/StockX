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
/// **Performance design — two layers of O(1) optimisation:**
///
/// **Layer 1 — O(1) lookup & mutation (dictionary)**
/// `symbolsMap: [String: StockSymbol]` is the primary, authoritative store.
/// Any price update is a single keyed subscript: O(1).
///
/// **Layer 2 — O(1) sort maintenance (rank-unchanged fast path + index store)**
/// The sorted display array `symbols` is derived from `symbolsMap` and kept in sync with two tricks:
///
/// - `indexMap: [String: Int]` caches every symbol's current position in `symbols`, giving O(1)
///   lookup for both the old array index (eliminates the former `firstIndex(where:)` O(n) scan)
///   and for boundary-neighbour access.
///
/// - **Rank-unchanged fast path (O(1) — dominant case in a live feed):**
///   Before touching the array, we check whether the new price still satisfies the sorted
///   invariant at the symbol's current slot (new price ≤ left neighbour AND ≥ right neighbour).
///   If so: mutate in-place + update map. Zero array surgery. Zero SwiftUI-diff noise.
///
/// - **Rank-changed slow path (O(log n) binary search + O(n) memory shift for ≤25 items):**
///   Only paid when the update genuinely moves the symbol to a different rank — rare in practice
///   since real price feeds move prices by fractional amounts.
///
/// **Why a linked list isn't better for this use case:**
/// A doubly-linked list would give O(1) pointer-swap for remove/insert, but SwiftUI's `ForEach`
/// requires a `RandomAccessCollection`. Linearising the list to an array each render costs O(n),
/// trading array-shift O(n) for list-flatten O(n) — a wash. The O(1) fast path above is the
/// correct solution: it avoids touching the array entirely for the dominant no-rank-change case.
@MainActor
@Observable
public final class PriceFeedViewModel {

    // MARK: - Public state

    /// Sorted display array for SwiftUI's `ForEach` — descending by `currentPrice`.
    public private(set) var symbols: [StockSymbol] = []
    public private(set) var connectionState: ConnectionState = .disconnected
    public private(set) var isFeedActive = false

    // MARK: - Private state

    /// Primary O(1) store — maps symbol ID → StockSymbol.
    private var symbolsMap: [String: StockSymbol] = [:]

    /// O(1) position index — maps symbol ID → current index in `symbols`.
    /// Kept in sync with `symbols` on every structural change.
    private var indexMap: [String: Int] = [:]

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

        // Build map + sorted array + index map in one pass.
        var map = [String: StockSymbol](minimumCapacity: initialSymbols.count)
        for symbol in initialSymbols { map[symbol.id] = symbol }
        self.symbolsMap = map

        let sorted = initialSymbols.sorted { $0.currentPrice > $1.currentPrice }
        self.symbols = sorted
        self.indexMap = buildIndexMap(from: sorted)

        setupBindings()
    }

    // MARK: - O(1) Public Accessor

    /// Returns the symbol for a given ID in **O(1)** time.
    public func symbol(for id: String) -> StockSymbol? {
        symbolsMap[id]
    }

    // MARK: - Bindings

    private func setupBindings() {
        connectionStatePublisher
            .sink { [weak self] state in
                guard let self else { return }
                self.connectionState = state
                if state == .disconnected { self.isFeedActive = false }
            }
            .store(in: &cancellables)

        pricePublisher
            .sink { [weak self] update in
                guard let self else { return }
                self.handlePriceUpdate(update)
            }
            .store(in: &cancellables)
    }

    // MARK: - Price update hot path

    private func handlePriceUpdate(_ update: PriceUpdate) {
        // O(1) guard — unknown symbol, bail immediately.
        guard symbolsMap[update.symbol] != nil else { return }

        // O(1) guard — no actual price change, skip all work.
        let oldPrice = symbolsMap[update.symbol]!.currentPrice
        guard update.price != oldPrice else { return }

        // O(1) — mutate the authoritative dictionary entry.
        symbolsMap[update.symbol]?.updatePrice(update.price)
        guard let updated = symbolsMap[update.symbol] else { return }

        // O(1) — retrieve current position from index map.
        guard let currentIndex = indexMap[update.symbol] else { return }

        // ─────────────────────────────────────────────────────────
        // FAST PATH — O(1): rank unchanged.
        //
        // Check if the new price still satisfies the sorted invariant
        // at the symbol's current slot:
        //   new price ≤ price of left neighbour (higher in list)
        //   new price ≥ price of right neighbour (lower in list)
        // If both hold, no element has changed rank — mutate in-place.
        // ─────────────────────────────────────────────────────────
        let leftBound  = currentIndex > 0               ? symbols[currentIndex - 1].currentPrice : Double.infinity
        let rightBound = currentIndex < symbols.count - 1 ? symbols[currentIndex + 1].currentPrice : -Double.infinity

        if updated.currentPrice <= leftBound && updated.currentPrice >= rightBound {
            // In-place update — zero array surgery, zero SwiftUI diff cost.
            symbols[currentIndex] = updated
            return
        }

        // ─────────────────────────────────────────────────────────
        // SLOW PATH — O(log n) search + O(n) shift:
        // The symbol genuinely moved rank. Remove from old slot,
        // binary-search the new slot, insert, then rebuild indexMap.
        // Paid rarely in a real price feed (large price jumps only).
        // ─────────────────────────────────────────────────────────
        symbols.remove(at: currentIndex)
        let newIndex = sortedInsertionIndex(for: updated.currentPrice)
        symbols.insert(updated, at: newIndex)

        // Rebuild the index map only when structure actually changed.
        // O(n) — but only on rank changes, not every tick.
        indexMap = buildIndexMap(from: symbols)
    }

    // MARK: - Helpers

    /// Builds an O(1)-lookup index map from a sorted array. Called only on structural change.
    private func buildIndexMap(from sorted: [StockSymbol]) -> [String: Int] {
        var map = [String: Int](minimumCapacity: sorted.count)
        for (index, symbol) in sorted.enumerated() {
            map[symbol.id] = index
        }
        return map
    }

    /// Binary search for descending-sorted insertion index. O(log n).
    private func sortedInsertionIndex(for price: Double) -> Int {
        var low = 0
        var high = symbols.count
        while low < high {
            let mid = (low + high) / 2
            if symbols[mid].currentPrice > price { low = mid + 1 } else { high = mid }
        }
        return low
    }

    // MARK: - Intents

    public func toggleFeed() {
        isFeedActive ? stopFeed() : startFeed()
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
