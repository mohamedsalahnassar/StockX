//
//  StockRepositoryTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXCore

struct StockRepositoryTests {

    @Test("DefaultStockRepository provides 25 unique symbols")
    func testInitialStocks() {
        let repository = DefaultStockRepository()
        let stocks = repository.getInitialStocks()
        
        #expect(stocks.count == 25, "The repository should provide exactly 25 stocks as per constraints.")
        
        let uniqueSymbols = Set(stocks.map { $0.id })
        #expect(uniqueSymbols.count == 25, "All 25 stock symbols must be unique.")
    }
}