//
//  PriceUpdate.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation

public struct PriceUpdate: Codable, Sendable, Equatable {
    public let symbol: String
    public let price: Double
    public let timestamp: Date
    
    public init(symbol: String, price: Double, timestamp: Date = Date()) {
        self.symbol = symbol
        self.price = price
        self.timestamp = timestamp
    }
}