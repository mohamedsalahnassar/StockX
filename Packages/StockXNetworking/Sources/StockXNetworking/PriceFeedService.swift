//
//  PriceFeedService.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Combine
import Foundation
import StockXCore

/// A service responsible for managing the connection to the WebSocket server,
/// sending simulated price updates periodically, and listening for the echoed responses.
@MainActor
public final class PriceFeedService {
    
    private let webSocketClient: any WebSocketClient
    private let repository: any StockRepository
    private var feedTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()
    
    /// The update interval in seconds.
    public var updateInterval: TimeInterval = 2.0
    
    // Subjects backing the public publishers
    private let priceUpdateSubject = PassthroughSubject<PriceUpdate, Never>()
    
    /// Publisher broadcasting price updates originating from the WebSocket echo.
    public var priceUpdatePublisher: AnyPublisher<PriceUpdate, Never> {
        priceUpdateSubject.eraseToAnyPublisher()
    }
    
    /// Publisher passing through the WebSocket connection state.
    public var connectionStatePublisher: AnyPublisher<ConnectionState, Never> {
        webSocketClient.connectionStatePublisher
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    /// Dependency injection initializer for testing
    public init(webSocketClient: any WebSocketClient, repository: any StockRepository) {
        self.webSocketClient = webSocketClient
        self.repository = repository
        setupBindings()
    }
    
    /// Default initializer hitting the postman echo server via `URLSessionWebSocketClient`
    public init(repository: any StockRepository) {
        guard let url = URL(string: "wss://ws.postman-echo.com/raw") else {
            fatalError("Invalid URL for WebSocket server.")
        }
        self.webSocketClient = URLSessionWebSocketClient(url: url)
        self.repository = repository
        setupBindings()
    }
    
    private func setupBindings() {
        // Observe messages from the WebSocket and decode them back into PriceUpdates
        webSocketClient.messagePublisher
            // Receive on main to ensure we always publish strictly on the main thread
            .receive(on: DispatchQueue.main)
            .sink { [weak self] messageJSON in
                self?.handleIncomingMessage(messageJSON)
            }
            .store(in: &cancellables)
    }
    
    private func handleIncomingMessage(_ jsonString: String) {
        guard let data = jsonString.data(using: .utf8) else { return }
        let decoder = JSONDecoder()
        do {
            let update = try decoder.decode(PriceUpdate.self, from: data)
            priceUpdateSubject.send(update)
        } catch {
            print("Failed to decode echoed price update: \(error)")
        }
    }
    
    /// Starts the feed: connects to the socket and kicks off the timer loop
    public func start() {
        guard feedTask == nil else { return }
        
        feedTask = Task { [weak self] in
            guard let self = self else { return }
            do {
                try await self.webSocketClient.connect()
                // Begin the simulate and send loop
                await self.simulateAndSendFeed()
            } catch {
                print("Failed to start PriceFeedService: \(error)")
                self.feedTask = nil
            }
        }
    }
    
    /// Stops the feed: halts the timer and disconnects the socket
    public func stop() {
        feedTask?.cancel()
        feedTask = nil
        Task { [weak self] in
            await self?.webSocketClient.disconnect()
        }
    }
    
    /// Simulates stock prices natively fetching the initial list from the repository,
    /// and periodically sending random drift over the socket to simulate the feed
    private func simulateAndSendFeed() async {
        var currentPrices = repository.getInitialStocks().reduce(into: [String: Double]()) { dict, stock in
            dict[stock.id] = stock.currentPrice
        }
        
        while !Task.isCancelled {
            // Apply a small random drift to each price (-5% to +5%)
            let updates: [PriceUpdate] = currentPrices.keys.map { symbol in
                let current = currentPrices[symbol] ?? 100.0
                let drift = Double.random(in: 0.95...1.05)
                let newPrice = current * drift
                
                // Keep bounding the drift so numbers don't go totally crazy
                let boundedPrice = max(5.0, newPrice)
                
                currentPrices[symbol] = boundedPrice
                return PriceUpdate(symbol: symbol, price: boundedPrice)
            }
            
            // Encode and dispatch each update through the socket
            let encoder = JSONEncoder()
            for update in updates {
                if Task.isCancelled { break }
                do {
                    let data = try encoder.encode(update)
                    if let json = String(data: data, encoding: .utf8) {
                        try await self.webSocketClient.send(json)
                    }
                } catch {
                    print("Failed to encode/send price update for \(update.symbol): \(error)")
                }
            }
            
            // Wait based on configured interval before next batch
            do {
                try await Task.sleep(nanoseconds: UInt64(updateInterval * 1_000_000_000))
            } catch {
                break
            }
        }
    }
}