//
//  StockXApp.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import SwiftUI
import Combine
import StockXCore
import StockXNetworking
import StockXUI

@main
struct StockXApp: App {
    
    // Core Dependencies
    private let feedService: PriceFeedService
    private let repository: any StockRepository
    
    // App-level State
    @State private var feedViewModel: PriceFeedViewModel
    @State private var isSettingsPresented = false
    
    init() {
        self.repository = DefaultStockRepository()
        self.feedService = PriceFeedService(repository: DefaultStockRepository())
        
        // Initialize the top-level View Model using the repository's initial state
        // and bridging the Combine publishers from the feed service.
        let initialStocks = repository.getInitialStocks()
        let service = self.feedService
        
        let vm = PriceFeedViewModel(
            initialSymbols: initialStocks,
            pricePublisher: service.priceUpdatePublisher,
            connectionStatePublisher: service.connectionStatePublisher,
            startAction: { service.start() },
            stopAction: { service.stop() }
        )
        _feedViewModel = State(wrappedValue: vm)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                feedViewModel: feedViewModel,
                feedService: feedService
            )
        }
    }
}