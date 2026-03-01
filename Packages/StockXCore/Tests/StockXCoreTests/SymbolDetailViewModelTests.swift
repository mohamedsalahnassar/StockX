//
//  SymbolDetailViewModelTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
import Combine
import Foundation
@testable import StockXCore

@MainActor
struct SymbolDetailViewModelTests {

    @Test("Detail ViewModel only updates for its selected symbol")
    func testSymbolFiltering() {
        let initialSymbol = StockSymbol(id: "AAPL", name: "Apple", description: "Desc", currentPrice: 100.0)
        let priceSubject = PassthroughSubject<PriceUpdate, Never>()
        
        let viewModel = SymbolDetailViewModel(
            symbol: initialSymbol,
            pricePublisher: priceSubject.eraseToAnyPublisher()
        )
        
        #expect(viewModel.symbol.currentPrice == 100.0)
        
        // Send unrelated update
        let unrelatedUpdate = PriceUpdate(symbol: "MSFT", price: 50.0)
        priceSubject.send(unrelatedUpdate)
        
        #expect(viewModel.symbol.currentPrice == 100.0, "The AAPL detail should not have updated from an MSFT price emit.")
        
        // Send related update
        let relatedUpdate = PriceUpdate(symbol: "AAPL", price: 105.0)
        priceSubject.send(relatedUpdate)
        
        #expect(viewModel.symbol.currentPrice == 105.0)
        #expect(viewModel.symbol.priceDirection == .up)
    }
}