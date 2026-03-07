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
/// **Two-structure design — why it's the simplest correct solution:**
///
/// We maintain exactly two data structures:
///
///   1. `symbolsMap: [String: StockSymbol]` — the authoritative store.
///      Every price update is a single O(1) keyed write; the source of truth for
///      `symbol(for:)` lookups from navigation.
///
///   2. `symbols: [StockSymbol]` — the sorted display array consumed by SwiftUI's
///      `ForEach`. Descending by `currentPrice`.
///
/// **Why not three structures (dropping `indexMap`):**
/// The previous design kept a third `indexMap: [String: Int]` to cache each symbol's
/// array position, enabling O(1) rank-unchanged detection. That bought a minor win
/// but added a second dictionary that had to be kept in sync on every rank change.
/// For n = 25 symbols, `log₂(25) ≈ 5 comparisons`, so binary search by the symbol's
/// **old price** (which we have for free before mutating) finds the slot in ≤5 steps —
/// practically indistinguishable from O(1). The simpler design is preferred.
///
/// **Hot-path per price tick:**
///
///   • O(1)      — guard: symbol present in map, price actually changed
///   • O(1)      — mutate `symbolsMap` by key
///   • O(log n)  — binary-search for current slot using the OLD price
///   • O(1)      — neighbour check: if rank unchanged, update in-place → done ← dominant case
///   • O(log n)  — binary-search new insertion point (rank-changed path only)
///   • O(n)      — array remove+insert shift (rank-changed path only; n ≤ 25 = ~25 copies)
///
/// **Why a linked list doesn't help:**
/// O(1) pointer-swap for remove/insert requires no memory shift, but SwiftUI's `ForEach`
/// needs a `RandomAccessCollection`. Linearising the list to an array each render costs O(n)
/// — the same as an array shift. No net gain.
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

        pricePublisher
            .sink { [weak self] update in
                self?.handlePriceUpdate(update)
            }
            .store(in: &cancellables)
    }

    // MARK: - Price update hot path

    private func handlePriceUpdate(_ update: PriceUpdate) {
        // O(1) — bail if symbol is unknown.
        guard let existing = symbolsMap[update.symbol] else { return }

        // O(1) — bail if price hasn't actually changed; no-op.
        let oldPrice = existing.currentPrice
        guard update.price != oldPrice else { return }

        // O(1) — mutate the dictionary entry (source of truth).
        symbolsMap[update.symbol]?.updatePrice(update.price)
        guard let updated = symbolsMap[update.symbol] else { return }

        // O(log n) — locate the symbol's current slot in the sorted array
        // by binary-searching on its OLD price (captured above, before mutation).
        // For n = 25: ≤ 5 comparisons — negligibly different from O(1) in practice.
        guard let currentIndex = findSortedIndex(id: update.symbol, price: oldPrice) else { return }

        // ─── Fast path — O(1): rank unchanged ────────────────────────────────
        // Check whether the new price still satisfies the sorted invariant at
        // the current slot (new price ≤ left neighbour AND ≥ right neighbour).
        // This is the dominant case in a live feed: most ticks are tiny
        // fluctuations that don't move a symbol's rank. Mutate in-place; done.
        let leftBound  = currentIndex > 0                ? symbols[currentIndex - 1].currentPrice : Double.infinity
        let rightBound = currentIndex < symbols.count - 1 ? symbols[currentIndex + 1].currentPrice : -Double.infinity

        if updated.currentPrice <= leftBound && updated.currentPrice >= rightBound {
            symbols[currentIndex] = updated
            return
        }

        // ─── Slow path — O(log n) + O(n): rank changed ───────────────────────
        // Remove from the current slot, binary-search the new insertion point,
        // and insert. Paid only when the update genuinely moves a symbol's rank.
        symbols.remove(at: currentIndex)
        let newIndex = sortedInsertionIndex(for: updated.currentPrice)
        symbols.insert(updated, at: newIndex)
    }

    // MARK: - Sorted-array helpers

    /// Finds the index of a symbol by a combination of binary search on `price`
    /// and a linear scan within any tied-price band. O(log n) amortised.
    ///
    /// We search by OLD price (before the update) so the array is still in a
    /// consistent state when we call this.
    private func findSortedIndex(id: String, price: Double) -> Int? {
        // Binary search in a descending array to find any element at `price`.
        var low = 0, high = symbols.count - 1
        while low <= high {
            let mid = (low + high) / 2
            let midPrice = symbols[mid].currentPrice
            if midPrice == price {
                // Found the price band. Scan left and right for the exact ID.
                // Ties are rare in a real feed, so this branch is O(1) in practice.
                var i = mid
                while i >= 0 && symbols[i].currentPrice == price {
                    if symbols[i].id == id { return i }
                    i -= 1
                }
                i = mid + 1
                while i < symbols.count && symbols[i].currentPrice == price {
                    if symbols[i].id == id { return i }
                    i += 1
                }
                return nil // shouldn't happen if map and array are in sync
            } else if midPrice > price {
                low = mid + 1
            } else {
                high = mid - 1
            }
        }
        return nil
    }

    /// Binary search for the insertion index maintaining descending order. O(log n).
    private func sortedInsertionIndex(for price: Double) -> Int {
        var low = 0, high = symbols.count
        while low < high {
            let mid = (low + high) / 2
            symbols[mid].currentPrice > price ? (low = mid + 1) : (high = mid)
        }
        return low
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
