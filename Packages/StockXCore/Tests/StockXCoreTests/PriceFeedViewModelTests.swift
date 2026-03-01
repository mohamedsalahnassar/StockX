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
        let repo = DefaultStockRepository()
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
        #expect(viewModel.symbols.count == 25)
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
}