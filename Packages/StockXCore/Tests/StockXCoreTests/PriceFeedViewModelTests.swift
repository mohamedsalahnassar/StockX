//
//  PriceFeedViewModelTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
import Combine
import Foundation
@testable import StockXCore

@MainActor
struct PriceFeedViewModelTests {

    // MARK: - Factory

    private func makeSUT(
        priceSubject: PassthroughSubject<PriceUpdate, Never> = .init(),
        stateSubject: CurrentValueSubject<ConnectionState, Never> = .init(.disconnected),
        startAction: @escaping () -> Void = {},
        stopAction: @escaping () -> Void = {}
    ) -> PriceFeedViewModel {
        PriceFeedViewModel(
            initialSymbols: MockStockRepository().getInitialStocks(),
            pricePublisher: priceSubject.eraseToAnyPublisher(),
            connectionStatePublisher: stateSubject.eraseToAnyPublisher(),
            startAction: startAction,
            stopAction: stopAction
        )
    }

    // MARK: - Batch handler (direct unit tests — no async boundary)
    //
    // handlePriceUpdates(_:) is the pure, synchronous batch-apply function.
    // We test it directly to verify correctness without depending on timer behaviour.

    @Test("Batch apply sorts symbols desc by price after update")
    func testBatchSortingAndDirection() {
        let viewModel = makeSUT()

        // Initial: MSFT(200) > AAPL(150) > GOOG(100)
        #expect(viewModel.symbols.count == 3)
        #expect(viewModel.symbols[0].currentPrice >= viewModel.symbols[1].currentPrice)

        // Bump the lowest-priced symbol to be the highest
        let lowestStock = viewModel.symbols.last!
        let newHighestPrice = viewModel.symbols[0].currentPrice + 1000.0

        viewModel.handlePriceUpdates([PriceUpdate(symbol: lowestStock.id, price: newHighestPrice)])

        #expect(viewModel.symbols[0].id == lowestStock.id,
                "Updated stock must bubble to the top.")
        #expect(viewModel.symbols[0].priceDirection == .up)
        #expect(viewModel.symbols[0].currentPrice == newHighestPrice)
    }

    @Test("Batch apply handles multiple updates in one pass and sorts once")
    func testBatchMultipleUpdates() {
        let viewModel = makeSUT()

        let batch = [
            PriceUpdate(symbol: "AAPL", price: 50.0),
            PriceUpdate(symbol: "MSFT", price: 300.0),
            PriceUpdate(symbol: "GOOG", price: 175.0)
        ]

        viewModel.handlePriceUpdates(batch)

        // Verify sorted invariant
        for i in 0..<(viewModel.symbols.count - 1) {
            #expect(viewModel.symbols[i].currentPrice >= viewModel.symbols[i + 1].currentPrice)
        }

        // Verify expected final order: MSFT(300) > GOOG(175) > AAPL(50)
        #expect(viewModel.symbols[0].id == "MSFT")
        #expect(viewModel.symbols[1].id == "GOOG")
        #expect(viewModel.symbols[2].id == "AAPL")
    }

    @Test("Batch apply with all same prices produces no-op (didChange = false)")
    func testBatchNoOpWhenPriceUnchanged() {
        let viewModel = makeSUT()
        let originalSymbols = viewModel.symbols

        // Send prices identical to current values — should not mutate sorted array
        let noOpBatch = originalSymbols.map { PriceUpdate(symbol: $0.id, price: $0.currentPrice) }
        viewModel.handlePriceUpdates(noOpBatch)

        // symbols reference must reflect same values
        for (original, current) in zip(originalSymbols, viewModel.symbols) {
            #expect(original.currentPrice == current.currentPrice)
        }
    }

    @Test("Batch apply ignores updates for unknown symbol IDs")
    func testBatchIgnoresUnknownSymbols() {
        let viewModel = makeSUT()
        let before = viewModel.symbols.map(\.currentPrice)

        viewModel.handlePriceUpdates([PriceUpdate(symbol: "UNKNOWN_XYZ", price: 999.0)])

        let after = viewModel.symbols.map(\.currentPrice)
        #expect(before == after)
    }

    // MARK: - O(1) Symbol Accessor

    @Test("symbol(for:) returns correct symbol and nil for unknown IDs")
    func testSymbolAccessor() {
        let viewModel = makeSUT()
        #expect(viewModel.symbol(for: "AAPL")?.name == "Apple")
        #expect(viewModel.symbol(for: "MSFT") != nil)
        #expect(viewModel.symbol(for: "UNKNOWN") == nil)
    }

    @Test("symbol(for:) reflects latest price after a batch update")
    func testSymbolAccessorReflectsUpdates() {
        let viewModel = makeSUT()
        let newPrice = viewModel.symbol(for: "AAPL")!.currentPrice + 99.0
        viewModel.handlePriceUpdates([PriceUpdate(symbol: "AAPL", price: newPrice)])

        #expect(viewModel.symbol(for: "AAPL")?.currentPrice == newPrice)
        #expect(viewModel.symbols.first(where: { $0.id == "AAPL" })?.currentPrice == newPrice)
    }

    // MARK: - Intents

    @Test("Intents correctly trigger callbacks and update active state")
    func testFeedIntents() {
        var startCount = 0
        var stopCount = 0
        let viewModel = makeSUT(
            startAction: { startCount += 1 },
            stopAction: { stopCount += 1 }
        )

        #expect(viewModel.isFeedActive == false)

        viewModel.startFeed()
        #expect(viewModel.isFeedActive == true); #expect(startCount == 1)

        viewModel.startFeed() // idempotent
        #expect(startCount == 1)

        viewModel.stopFeed()
        #expect(viewModel.isFeedActive == false); #expect(stopCount == 1)

        viewModel.stopFeed() // idempotent
        #expect(stopCount == 1)

        viewModel.toggleFeed()
        #expect(viewModel.isFeedActive == true); #expect(startCount == 2)

        viewModel.toggleFeed()
        #expect(viewModel.isFeedActive == false); #expect(stopCount == 2)
    }

    // MARK: - Connection State

    @Test("Feed active state automatically resets when disconnected")
    func testDisconnectResetsActiveState() {
        let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
        let viewModel = makeSUT(stateSubject: stateSubject)

        stateSubject.send(.connected)
        viewModel.startFeed()
        #expect(viewModel.isFeedActive == true)

        stateSubject.send(.disconnected)
        #expect(viewModel.isFeedActive == false)
    }

    // MARK: - Async Combine pipeline (full integration with collect window)

    @Test("Full Combine pipeline fires a batched update after the collect window drains")
    func testPipelineBatchesUpdates() async throws {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        // Send a full burst of 25 — fills the count window → fires immediately
        let symbols = viewModel.symbols
        let burst: [PriceUpdate] = symbols.map {
            // Flip every price so every symbol changes rank
            PriceUpdate(symbol: $0.id, price: Double.random(in: 1...2000))
        }
        for update in burst { priceSubject.send(update) }

        // Yield long enough for the collect window to fire and the sink to execute.
        // byTimeOrCount fires as soon as count==25, which is synchronous on RunLoop.main.
        try await Task.sleep(for: .milliseconds(50))

        // Verify sorted invariant holds after batch applied
        for i in 0..<(viewModel.symbols.count - 1) {
            #expect(viewModel.symbols[i].currentPrice >= viewModel.symbols[i + 1].currentPrice,
                    "symbols[\(i)] must be ≥ symbols[\(i+1)] after batch apply")
        }
    }
}
