//
//  StockSymbolTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXCore
import Foundation

struct StockSymbolTests {

    @Test("Price direction updates correctly when price increases")
    func testPriceDirectionUp() {
        var symbol = StockSymbol(id: "AAPL", name: "Apple", description: "Desc", currentPrice: 100.0)
        #expect(symbol.priceDirection == .unchanged)
        
        symbol.updatePrice(105.0)
        #expect(symbol.currentPrice == 105.0)
        #expect(symbol.previousPrice == 100.0)
        #expect(symbol.priceDirection == .up)
    }

    @Test("Price direction updates correctly when price decreases")
    func testPriceDirectionDown() {
        var symbol = StockSymbol(id: "AAPL", name: "Apple", description: "Desc", currentPrice: 100.0)
        
        symbol.updatePrice(95.0)
        #expect(symbol.currentPrice == 95.0)
        #expect(symbol.previousPrice == 100.0)
        #expect(symbol.priceDirection == .down)
    }

    @Test("Price direction behaves correctly on unchanged price update")
    func testPriceDirectionUnchanged() {
        var symbol = StockSymbol(id: "AAPL", name: "Apple", description: "Desc", currentPrice: 100.0)
        
        symbol.updatePrice(100.0)
        #expect(symbol.currentPrice == 100.0)
        // updatePrice guards against no-op updates, so direction shouldn't change
        #expect(symbol.priceDirection == .unchanged)
        
        // Let's manually set current price to same value to trigger didSet
        symbol.currentPrice = 100.0
        #expect(symbol.priceDirection == .unchanged)
    }
    
    @Test("PriceUpdate correctly encodes and decodes")
    func testPriceUpdateCodable() throws {
        let update = PriceUpdate(symbol: "AAPL", price: 150.0, timestamp: Date(timeIntervalSince1970: 1000))
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(update)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(PriceUpdate.self, from: data)
        
        #expect(decoded.symbol == "AAPL")
        #expect(decoded.price == 150.0)
        #expect(decoded.timestamp == Date(timeIntervalSince1970: 1000))
    }
    
    @Test("StockSymbol initializers properly assign properties and defaults")
    func testStockSymbolInitializers() {
        let symbol1 = StockSymbol(id: "TEST", name: "Test Corp", description: "A test stock", currentPrice: 50.0)
        
        #expect(symbol1.id == "TEST")
        #expect(symbol1.name == "Test Corp")
        #expect(symbol1.description == "A test stock")
        #expect(symbol1.currentPrice == 50.0)
        #expect(symbol1.previousPrice == 50.0)
        #expect(symbol1.priceDirection == .unchanged)
    }
}