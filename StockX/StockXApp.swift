//
//  StockXApp.swift
//  StockX
//
//  Created by Mohamed Nassar.
//

import SwiftUI
import Combine
import StockXCore
import StockXNetworking
import StockXUI

@main
struct StockXApp: App {
    
    // Core Dependencies
    private let feedService = PriceFeedService.shared
    private let repository = DefaultStockRepository()
    
    // App-level State
    @State private var feedViewModel: PriceFeedViewModel
    @State private var isSettingsPresented = false
    
    init() {
        // Initialize the top-level View Model using the repository's initial state
        // and bridging the Combine publishers from the feed service.
        let initialStocks = repository.getInitialStocks()
        let service = PriceFeedService.shared
        
        let vm = PriceFeedViewModel(
            initialSymbols: initialStocks,
            pricePublisher: service.priceUpdatePublisher,
            connectionStatePublisher: service.connectionStatePublisher.map {
                switch $0 {
                case .connected: return "Connected"
                case .connecting: return "Connecting"
                case .disconnected: return "Disconnected"
                }
            }.eraseToAnyPublisher(),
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
