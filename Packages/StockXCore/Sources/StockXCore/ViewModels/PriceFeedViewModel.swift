//
//  PriceFeedViewModel.swift
//  StockXCore
//
//  Created by Mohamed Nassar.
//

import Combine
import Foundation
import Observation

/// The view model backing the main feed screen.
/// It observes the shared networking service and provides bound `StockSymbol` updates via `@Observable`.
@MainActor
@Observable
public final class PriceFeedViewModel {
    
    // Abstracted networking dependencies
    // In a real larger app we'd inject protocols, but here we can accept Combine publishers
    // to keep things neat and decoupled while adhering to the coding challenge
    private let pricePublisher: AnyPublisher<PriceUpdate, Never>
    private let connectionStatePublisher: AnyPublisher<String, Never> 
    
    // Injected service reference, using `Any` internally so Core doesn't strictly depend on Networking concrete types,
    // though in this SPM setup Core is independent. We will inject the publishers upon init.
    // To keep it simple based on the challenge constraints, we'll design this to take publishers.
    
    public private(set) var symbols: [StockSymbol] = []
    public private(set) var connectionState: String = "Disconnected" // Store as string for UI simplicity
    public private(set) var isFeedActive = false
    
    private var cancellables = Set<AnyCancellable>()
    private var isConnected = false
    
    // Callbacks for the UI to trigger Networking layer actions
    private let startAction: () -> Void
    private let stopAction: () -> Void
    
    public init(
        initialSymbols: [StockSymbol],
        pricePublisher: AnyPublisher<PriceUpdate, Never>,
        connectionStatePublisher: AnyPublisher<String, Never>,
        startAction: @escaping () -> Void,
        stopAction: @escaping () -> Void
    ) {
        self.symbols = initialSymbols.sorted(by: { $0.currentPrice > $1.currentPrice })
        self.pricePublisher = pricePublisher
        self.connectionStatePublisher = connectionStatePublisher
        self.startAction = startAction
        self.stopAction = stopAction
        
        setupBindings()
    }
    
    private func setupBindings() {
        // Observe connection state
        connectionStatePublisher
            .sink { [weak self] stateString in
                guard let self = self else { return }
                self.connectionState = stateString
                self.isConnected = (stateString == "Connected")
                
                // Keep the toggle synced with the underlying socket state
                if stateString == "Disconnected" {
                    self.isFeedActive = false
                }
            }
            .store(in: &cancellables)
        
        // Observe prices
        pricePublisher
            .sink { [weak self] update in
                guard let self = self else { return }
                self.handlePriceUpdate(update)
            }
            .store(in: &cancellables)
    }
    
    private func handlePriceUpdate(_ update: PriceUpdate) {
        // Find the index of the symbol
        guard let index = symbols.firstIndex(where: { $0.id == update.symbol }) else { return }
        
        // Mutate the price. The struct's `currentPrice` didSet will automatically calculate `priceDirection`
        symbols[index].updatePrice(update.price)
        
        // Re-sort the array desc by price
        symbols.sort { $0.currentPrice > $1.currentPrice }
    }
    
    // MARK: - Intents
    
    public func toggleFeed() {
        if isFeedActive {
            stopFeed()
        } else {
            startFeed()
        }
    }
    
    public func startFeed() {
        guard !isFeedActive else { return }
        isFeedActive = true
        startAction()
    }
    
    public func stopFeed() {
        guard isFeedActive else { return }
        isFeedActive = false
        stopAction()
    }
}
