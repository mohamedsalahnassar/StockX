//
//  MockStockRepository.swift
//  StockXCoreTests
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation
@testable import StockXCore

struct MockStockRepository: StockRepository {
    func getInitialStocks() -> [StockSymbol] {
        return [
            // Return at least enough mock stocks for sorting tests
            StockSymbol(id: "AAPL", name: "Apple", description: "Apple desc", currentPrice: 150.0),
            StockSymbol(id: "MSFT", name: "Microsoft", description: "MSFT desc", currentPrice: 200.0),
            StockSymbol(id: "GOOG", name: "Google", description: "Google desc", currentPrice: 100.0)
        ]
    }
}
