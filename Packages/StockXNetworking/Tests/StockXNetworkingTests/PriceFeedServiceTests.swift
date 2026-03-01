//
//  PriceFeedServiceTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
import Combine
import Foundation
@testable import StockXNetworking
@testable import StockXCore

struct MockStockRepository: StockRepository {
    func getInitialStocks() -> [StockSymbol] {
        return [
            StockSymbol(id: "AAPL", name: "Apple", description: "Desc", currentPrice: 100.0)
        ]
    }
}

@MainActor
struct PriceFeedServiceTests {

    @Test("Service starts connection and begins dispatching generated updates")
    func testServiceStartAndPublish() async throws {
        let mockClient = MockWebSocketClient()
        let mockRepo = MockStockRepository()
        let service = PriceFeedService(webSocketClient: mockClient, repository: mockRepo)
        // lower interval to make test run fast
        service.updateInterval = 0.01 
        
        var receivedUpdates = [PriceUpdate]()
        var cancellables = Set<AnyCancellable>()
        
        // Wait and capture a few updates
        let expectation = expectation(description: "Receive updates")
        
        service.priceUpdatePublisher
            .sink { update in
                receivedUpdates.append(update)
                if receivedUpdates.count >= 5 {
                    Task {
                        await expectation.fulfill()
                    }
                }
            }
            .store(in: &cancellables)
            
        service.start()
        
        await fulfillment(of: [expectation], timeout: 2.0)
        
        service.stop()
        
        // Let the async disconnect Task run
        try? await Task.sleep(nanoseconds: 10_000_000)
        
        #expect(mockClient.connectCallCount == 1, "Service should connect exactly once upon start")
        #expect(mockClient.disconnectCallCount == 1, "Service should disconnect exactly once upon stop")
        #expect(mockClient.sentMessages.count >= 5, "Service should have sent generated mocked messages")
        #expect(receivedUpdates.count >= 5, "Service should have echoed and decoded updates")
        
        // Ensure symbols matched expected format
        let firstUpdate = try #require(receivedUpdates.first)
        #expect(!firstUpdate.symbol.isEmpty)
        #expect(firstUpdate.price > 0)
    }
    
    @Test("Service stop() cancels the active data feed and disconnects socket")
    func testServiceStop() async throws {
        let mockClient = MockWebSocketClient()
        let mockRepo = MockStockRepository()
        let service = PriceFeedService(webSocketClient: mockClient, repository: mockRepo)
        
        service.start()
        
        // Wait briefly for start to boot
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        #expect(mockClient.connectCallCount == 1)
        
        service.stop()
        
        // Wait for teardown
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        #expect(mockClient.disconnectCallCount == 1)
        
        // If we call stop again, it should be a safe no-op based on our code logic
        // Though disconnect might be called exactly 1+ times depending on exact concurrency alignment
        service.stop()
    }
    
    @Test("handleIncomingMessage gracefully handles malformed data without crashing")
    func testIncomingMalformedData() {
        let mockClient = MockWebSocketClient()
        let mockRepo = MockStockRepository()
        let service = PriceFeedService(webSocketClient: mockClient, repository: mockRepo)
        
        // Since handleIncomingMessage is private but gets triggered via the publisher,
        // we can simulate an external bad packet hitting the client.
        
        var receivedUpdates = [PriceUpdate]()
        var cancellables = Set<AnyCancellable>()
        
        service.priceUpdatePublisher
            .sink { update in
                receivedUpdates.append(update)
            }
            .store(in: &cancellables)
            
        // Valid JSON but bad schema
        mockClient.simulateIncomingMessage("{\"bad_key\": \"value\"}")
        
        // Completely malformed format
        mockClient.simulateIncomingMessage("NOT JSON AT ALL")
        
        // System must not crash, and nothing should have been emitted
        #expect(receivedUpdates.isEmpty)
    }
}

// Swift Testing expectation bridge since standard `expectation` is from XCTest.
// Note: In Swift Testing, it's often cleaner to use Swift Concurrency (e.g. `await Task.yield()`).
// For this callback loop scenario, we build a simple async wait mechanism.
func expectation(description: String) -> AsyncExpectation {
    return AsyncExpectation(description: description)
}

actor AsyncExpectation {
    let description: String
    private var isFulfilled = false
    
    init(description: String) {
        self.description = description
    }
    
    func fulfill() {
        isFulfilled = true
    }
    
    func check() -> Bool {
        return isFulfilled
    }
}

func fulfillment(of expectations: [AsyncExpectation], timeout: TimeInterval) async {
    let start = Date()
    while Date().timeIntervalSince(start) < timeout {
        var allFulfilled = true
        for exp in expectations {
            if await !exp.check() {
                allFulfilled = false
                break
            }
        }
        if allFulfilled { return }
        try? await Task.sleep(nanoseconds: 10_000_000) // 10ms
    }
}