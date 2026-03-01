//
//  MockWebSocketClient.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation
import Combine
@testable import StockXNetworking

public final class MockWebSocketClient: WebSocketClient, @unchecked Sendable {
    
    public var connectCallCount = 0
    public var disconnectCallCount = 0
    public var sentMessages: [String] = []
    
    private let messageSubject = PassthroughSubject<String, Never>()
    private let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
    
    public var messagePublisher: AnyPublisher<String, Never> {
        messageSubject.eraseToAnyPublisher()
    }
    
    public var connectionStatePublisher: AnyPublisher<ConnectionState, Never> {
        stateSubject.eraseToAnyPublisher()
    }
    
    public func connect() async throws {
        connectCallCount += 1
        stateSubject.send(.connected)
    }
    
    public func disconnect() async {
        disconnectCallCount += 1
        stateSubject.send(.disconnected)
    }
    
    public func send(_ message: String) async throws {
        sentMessages.append(message)
        // Auto echo for convenience in tests (like the real postman-echo.com)
        messageSubject.send(message)
    }
    
    public func simulateDisconnect() {
        stateSubject.send(.disconnected)
    }
}