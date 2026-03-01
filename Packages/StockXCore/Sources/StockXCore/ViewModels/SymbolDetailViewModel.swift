//
//  SymbolDetailViewModel.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Combine
import Foundation
import Observation

/// The view model backing the symbol detail screen.
/// It observes the shared networking service but filters only for the selected symbol.
@MainActor
@Observable
public final class SymbolDetailViewModel {
    
    public private(set) var symbol: StockSymbol
    private let pricePublisher: AnyPublisher<PriceUpdate, Never>
    private var cancellables = Set<AnyCancellable>()
    
    public init(symbol: StockSymbol, pricePublisher: AnyPublisher<PriceUpdate, Never>) {
        self.symbol = symbol
        self.pricePublisher = pricePublisher
        
        setupBindings()
    }
    
    private func setupBindings() {
        pricePublisher
            .filter { [weak self] update in
                update.symbol == self?.symbol.id
            }
            .sink { [weak self] update in
                // Only this specific symbol's updates will reach here
                self?.symbol.updatePrice(update.price)
            }
            .store(in: &cancellables)
    }
}