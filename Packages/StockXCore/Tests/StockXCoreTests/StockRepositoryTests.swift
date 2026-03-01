//
//  StockRepositoryTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXCore

struct StockRepositoryTests {

    @Test("MockStockRepository provides 3 unique symbols")
    func testInitialStocks() {
        let repository = MockStockRepository()
        let stocks = repository.getInitialStocks()
        
        #expect(stocks.count == 3, "The repository should provide exactly 3 mock stocks.")
        
        let uniqueSymbols = Set(stocks.map { $0.id })
        #expect(uniqueSymbols.count == 3, "All 3 stock symbols must be unique.")
    }
}