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

    // MARK: - Helpers

    /// Builds a ViewModel from MockStockRepository with controllable subjects.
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

    // MARK: - Tests

    @Test("ViewModel successfully sorts symbols desc by price upon update")
    func testSortingAndDirection() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
        let viewModel = makeSUT(priceSubject: priceSubject, stateSubject: stateSubject)

        // Ensure starting state
        #expect(viewModel.symbols.count == 3)
        #expect(viewModel.symbols[0].currentPrice >= viewModel.symbols[1].currentPrice)

        // Grab the lowest priced stock and bump it to be the highest
        let lowestPriceStock = viewModel.symbols.last!
        let newHighestPrice = viewModel.symbols[0].currentPrice + 1000.0

        priceSubject.send(PriceUpdate(symbol: lowestPriceStock.id, price: newHighestPrice))

        // Updated stock must bubble to the top of the sorted array
        #expect(viewModel.symbols[0].id == lowestPriceStock.id,
                "The updated stock should immediately bubble to the top position in the array.")
        #expect(viewModel.symbols[0].priceDirection == .up,
                "The price direction should be marked as up.")
        #expect(viewModel.symbols[0].currentPrice == newHighestPrice)
    }

    @Test("symbol(for:) returns the correct symbol in O(1) and nil for unknown IDs")
    func testSymbolAccessor() {
        let viewModel = makeSUT()

        // Known IDs should resolve instantly via the dictionary
        #expect(viewModel.symbol(for: "AAPL") != nil)
        #expect(viewModel.symbol(for: "AAPL")?.name == "Apple")
        #expect(viewModel.symbol(for: "MSFT") != nil)
        #expect(viewModel.symbol(for: "GOOG") != nil)

        // Unknown ID must return nil (no crash, no false positive)
        #expect(viewModel.symbol(for: "UNKNOWN") == nil)
    }

    @Test("symbol(for:) reflects latest price after an update")
    func testSymbolAccessorReflectsUpdates() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let viewModel = makeSUT(priceSubject: priceSubject)

        let originalPrice = viewModel.symbol(for: "AAPL")!.currentPrice
        let newPrice = originalPrice + 99.0

        priceSubject.send(PriceUpdate(symbol: "AAPL", price: newPrice))

        // Both the O(1) map accessor and the sorted display array must agree
        #expect(viewModel.symbol(for: "AAPL")?.currentPrice == newPrice,
                "Dictionary map must reflect the new price.")
        #expect(viewModel.symbols.first(where: { $0.id == "AAPL" })?.currentPrice == newPrice,
                "Sorted display array must also reflect the new price.")
    }

    @Test("Intents correctly trigger callbacks and update active state")
    func testFeedIntents() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
        var startCount = 0
        var stopCount = 0
        let viewModel = makeSUT(
            priceSubject: priceSubject,
            stateSubject: stateSubject,
            startAction: { startCount += 1 },
            stopAction: { stopCount += 1 }
        )

        // Initial state
        #expect(viewModel.isFeedActive == false)

        // Start intent
        viewModel.startFeed()
        #expect(viewModel.isFeedActive == true)
        #expect(startCount == 1)
        #expect(stopCount == 0)

        // Calling start again shouldn't do anything
        viewModel.startFeed()
        #expect(viewModel.isFeedActive == true)
        #expect(startCount == 1) // still 1

        // Stop intent
        viewModel.stopFeed()
        #expect(viewModel.isFeedActive == false)
        #expect(startCount == 1)
        #expect(stopCount == 1)

        // Calling stop again shouldn't do anything
        viewModel.stopFeed()
        #expect(viewModel.isFeedActive == false)
        #expect(stopCount == 1) // still 1

        // Toggle intent — on
        viewModel.toggleFeed()
        #expect(viewModel.isFeedActive == true)
        #expect(startCount == 2)

        // Toggle intent — off
        viewModel.toggleFeed()
        #expect(viewModel.isFeedActive == false)
        #expect(stopCount == 2)
    }

    @Test("Feed active state automatically resets when disconnected")
    func testDisconnectResetsActiveState() {
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
        let viewModel = makeSUT(priceSubject: priceSubject, stateSubject: stateSubject)

        // Simulate connecting and turning feed active
        stateSubject.send(.connected)
        viewModel.startFeed()
        #expect(viewModel.isFeedActive == true)

        // Simulate sudden disconnection from socket
        stateSubject.send(.disconnected)

        // The ViewModel should automatically toggle feed active to false
        #expect(viewModel.isFeedActive == false)
    }
}
