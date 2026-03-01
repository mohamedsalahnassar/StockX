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

    @Test("ViewModel successfully sorts symbols desc by price upon update")
    func testSortingAndDirection() {
        let repo = MockStockRepository()
        let initialStocks = repo.getInitialStocks()
        
        // Mock publishers
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let stateSubject = CurrentValueSubject<String, Never>("Disconnected")
        
        let viewModel = PriceFeedViewModel(
            initialSymbols: initialStocks,
            pricePublisher: priceSubject.eraseToAnyPublisher(),
            connectionStatePublisher: stateSubject.eraseToAnyPublisher(),
            startAction: {},
            stopAction: {}
        )
        
        // Ensure starting state
        #expect(viewModel.symbols.count == 3)
        #expect(viewModel.symbols[0].currentPrice >= viewModel.symbols[1].currentPrice)
        
        // Let's identify the lowest priced stock currently and bump it to be the highest
        let lowestPriceStock = viewModel.symbols.last!
        let newHighestPrice = viewModel.symbols[0].currentPrice + 1000.0
        
        let update = PriceUpdate(symbol: lowestPriceStock.id, price: newHighestPrice)
        priceSubject.send(update)
        
        // ViewModel handles binding synchronously under test conditions without explicit dispatching
        #expect(viewModel.symbols[0].id == lowestPriceStock.id, "The updated stock should immediately bubble to the top position in the array.")
        #expect(viewModel.symbols[0].priceDirection == .up, "The price direction should be marked as up.")
        #expect(viewModel.symbols[0].currentPrice == newHighestPrice)
    }
    
    @Test("Intents correctly trigger callbacks and update active state")
    func testFeedIntents() {
        let repo = MockStockRepository()
        let initialStocks = repo.getInitialStocks()
        
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
        
        var startCount = 0
        var stopCount = 0
        
        let viewModel = PriceFeedViewModel(
            initialSymbols: initialStocks,
            pricePublisher: priceSubject.eraseToAnyPublisher(),
            connectionStatePublisher: stateSubject.eraseToAnyPublisher(),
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
        
        // Toggle intent
        viewModel.toggleFeed()
        #expect(viewModel.isFeedActive == true)
        #expect(startCount == 2)
        
        viewModel.toggleFeed()
        #expect(viewModel.isFeedActive == false)
        #expect(stopCount == 2)
    }
    
    @Test("Feed active state automatically resets when disconnected")
    func testDisconnectResetsActiveState() {
        let repo = MockStockRepository()
        let initialStocks = repo.getInitialStocks()
        
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
        
        let viewModel = PriceFeedViewModel(
            initialSymbols: initialStocks,
            pricePublisher: priceSubject.eraseToAnyPublisher(),
            connectionStatePublisher: stateSubject.eraseToAnyPublisher(),
            startAction: {},
            stopAction: {}
        )
        
        // Simulate connecting and turning feed active
        stateSubject.send(.connected)
        viewModel.startFeed()
        #expect(viewModel.isFeedActive == true)
        
        // Simulate sudden disconnection from socket
        stateSubject.send(.disconnected)
        
        // The View Model should automatically toggle feed active to false
        #expect(viewModel.isFeedActive == false)
    }
}