//
//  StockSymbol.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation

public enum PriceDirection: Sendable, Equatable, Hashable {
    case up
    case down
    case unchanged
}

public struct StockSymbol: Identifiable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let description: String
    public var currentPrice: Double {
        didSet {
            // Automatically update direction when price changes
            if currentPrice > previousPrice {
                priceDirection = .up
            } else if currentPrice < previousPrice {
                priceDirection = .down
            } else {
                priceDirection = .unchanged
            }
        }
    }
    public var previousPrice: Double
    public var priceDirection: PriceDirection
    
    public init(
        id: String,
        name: String,
        description: String,
        currentPrice: Double,
        previousPrice: Double = 0.0,
        priceDirection: PriceDirection = .unchanged
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.currentPrice = currentPrice
        
        // If previous price wasn't specified, start with current price.
        // If it was 0.0 (the default), act as if there is no previous price yet.
        self.previousPrice = previousPrice == 0.0 ? currentPrice : previousPrice
        self.priceDirection = priceDirection
    }
    
    public mutating func updatePrice(_ newPrice: Double) {
        // Prevent unnecessary updates
        guard newPrice != currentPrice else { return }
        
        previousPrice = currentPrice
        currentPrice = newPrice
    }
}