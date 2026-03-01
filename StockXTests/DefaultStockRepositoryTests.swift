//
//  DefaultStockRepositoryTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockX
import StockXCore

struct DefaultStockRepositoryTests {

    @Test("DefaultStockRepository provides exactly 25 explicitly defined symbols")
    func testInitialStocksCount() {
        let repository = DefaultStockRepository()
        let stocks = repository.getInitialStocks()
        
        #expect(stocks.count == 25, "The repository must provide exactly 25 initial stock symbols.")
    }
    
    @Test("All stocks provided by DefaultStockRepository have unique IDs")
    func testUniqueSymbols() {
        let repository = DefaultStockRepository()
        let stocks = repository.getInitialStocks()
        
        // Map to a set to deduplicate IDs
        let uniqueIDs = Set(stocks.map { $0.id })
        
        #expect(uniqueIDs.count == stocks.count, "All stock IDs must be strictly unique.")
    }
    
    @Test("Essential tech stocks are present in the default payload")
    func testEssentialStocksPresence() {
        let repository = DefaultStockRepository()
        let stocks = repository.getInitialStocks()
        
        // Assert some key members
        #expect(stocks.contains { $0.id == "AAPL" }, "Apple (AAPL) should be in the initial payload.")
        #expect(stocks.contains { $0.id == "MSFT" }, "Microsoft (MSFT) should be in the initial payload.")
        #expect(stocks.contains { $0.id == "NVDA" }, "NVIDIA (NVDA) should be in the initial payload.")
        #expect(stocks.contains { $0.id == "TSLA" }, "Tesla (TSLA) should be in the initial payload.")
    }
}
