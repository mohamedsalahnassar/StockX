//
//  WebSocketClient.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Combine
import Foundation

import StockXCore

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