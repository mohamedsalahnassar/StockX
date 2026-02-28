//
//  WebSocketClient.swift
//  StockXNetworking
//
//  Created by Mohamed Nassar.
//

import Combine
import Foundation

public enum ConnectionState: Sendable, Equatable {
    case disconnected
    case connecting
    case connected
}

/// A protocol defining the interface for a WebSocket client.
public protocol WebSocketClient: Sendable {
    
    /// Connects to the WebSocket server.
    func connect() async throws
    
    /// Disconnects from the WebSocket server.
    func disconnect() async
    
    /// Sends a text message to the WebSocket server.
    func send(_ message: String) async throws
    
    /// Publisher yielding received messages.
    var messagePublisher: AnyPublisher<String, Never> { get }
    
    /// Publisher yielding connection state updates.
    var connectionStatePublisher: AnyPublisher<ConnectionState, Never> { get }
}
