//
//  StockRepository.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation

public protocol StockRepository: Sendable {
    func getInitialStocks() -> [StockSymbol]
}
