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

    // MARK: - Sorting & Direction

    @Test("ViewModel successfully sorts symbols desc by price upon update")
    func testSortingAndDirection() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        #expect(viewModel.symbols.count == 3)
        #expect(viewModel.symbols[0].currentPrice >= viewModel.symbols[1].currentPrice)

        let lowestPriceStock = viewModel.symbols.last!
        let newHighestPrice = viewModel.symbols[0].currentPrice + 1000.0

        priceSubject.send(PriceUpdate(symbol: lowestPriceStock.id, price: newHighestPrice))

        #expect(viewModel.symbols[0].id == lowestPriceStock.id,
                "The updated stock should bubble to the top.")
        #expect(viewModel.symbols[0].priceDirection == .up)
        #expect(viewModel.symbols[0].currentPrice == newHighestPrice)
    }

    @Test("Sorted array remains consistent after multiple sequential updates")
    func testSortedArrayConsistency() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        // Drive multiple price changes across all three symbols
        priceSubject.send(PriceUpdate(symbol: "AAPL", price: 50.0))
        priceSubject.send(PriceUpdate(symbol: "MSFT", price: 300.0))
        priceSubject.send(PriceUpdate(symbol: "GOOG", price: 175.0))

        // Verify the invariant: every element must be ≥ the next
        for i in 0..<(viewModel.symbols.count - 1) {
            #expect(viewModel.symbols[i].currentPrice >= viewModel.symbols[i + 1].currentPrice,
                    "symbols[\(i)] must be ≥ symbols[\(i+1)]")
        }

        // Verify expected final order: MSFT(300) > GOOG(175) > AAPL(50)
        #expect(viewModel.symbols[0].id == "MSFT")
        #expect(viewModel.symbols[1].id == "GOOG")
        #expect(viewModel.symbols[2].id == "AAPL")
    }

    // MARK: - O(1) Fast Path (rank-unchanged)

    @Test("In-place O(1) fast path: small price change that does not alter rank")
    func testRankUnchangedFastPath() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        // Initial order: MSFT(200) > AAPL(150) > GOOG(100)
        #expect(viewModel.symbols[1].id == "AAPL")

        // Move AAPL's price slightly — still between MSFT and GOOG → rank unchanged
        priceSubject.send(PriceUpdate(symbol: "AAPL", price: 155.0))

        // Order must remain the same
        #expect(viewModel.symbols[0].id == "MSFT")
        #expect(viewModel.symbols[1].id == "AAPL")
        #expect(viewModel.symbols[2].id == "GOOG")
        // But the price must have updated in-place
        #expect(viewModel.symbols[1].currentPrice == 155.0)
    }

    @Test("Rank-unchanged update is reflected by symbol(for:) accessor")
    func testFastPathReflectedInAccessor() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        priceSubject.send(PriceUpdate(symbol: "AAPL", price: 155.0)) // no rank change
        #expect(viewModel.symbol(for: "AAPL")?.currentPrice == 155.0)
    }

    // MARK: - O(1) Symbol Accessor

    @Test("symbol(for:) returns the correct symbol and nil for unknown IDs")
    func testSymbolAccessor() {
        let viewModel = makeSUT()
        #expect(viewModel.symbol(for: "AAPL")?.name == "Apple")
        #expect(viewModel.symbol(for: "MSFT") != nil)
        #expect(viewModel.symbol(for: "UNKNOWN") == nil)
    }

    @Test("symbol(for:) reflects the latest price after a rank-changing update")
    func testSymbolAccessorReflectsUpdates() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        let originalPrice = viewModel.symbol(for: "AAPL")!.currentPrice
        let newPrice = originalPrice + 999.0   // Forces a rank change

        priceSubject.send(PriceUpdate(symbol: "AAPL", price: newPrice))

        #expect(viewModel.symbol(for: "AAPL")?.currentPrice == newPrice,
                "Dictionary map must reflect the new price.")
        #expect(viewModel.symbols.first(where: { $0.id == "AAPL" })?.currentPrice == newPrice,
                "Sorted display array must also reflect the new price.")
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

        viewModel.startFeed()  // idempotent
        #expect(startCount == 1)

        viewModel.stopFeed()
        #expect(viewModel.isFeedActive == false); #expect(stopCount == 1)

        viewModel.stopFeed()   // idempotent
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
}
