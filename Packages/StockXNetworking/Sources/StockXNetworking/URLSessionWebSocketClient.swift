//
//  URLSessionWebSocketClient.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Combine
import Foundation
import StockXCore

/// A concrete implementation of `WebSocketClient` backed by `URLSessionWebSocketTask`.
public final class URLSessionWebSocketClient: WebSocketClient, @unchecked Sendable {
    
    private let url: URL
    private let session: URLSession
    private var webSocketTask: URLSessionWebSocketTask?
    
    // Subjects to back the exposed publishers
    private let messageSubject = PassthroughSubject<String, Never>()
    private let stateSubject = CurrentValueSubject<ConnectionState, Never>(.disconnected)
    
    // Used to bridge the async receive loops to Combine safely
    private var receiveTask: Task<Void, Error>?
    
    /// Publisher yielding received messages.
    public var messagePublisher: AnyPublisher<String, Never> {
        messageSubject.eraseToAnyPublisher()
    }
    
    /// Publisher yielding connection state updates.
    public var connectionStatePublisher: AnyPublisher<ConnectionState, Never> {
        stateSubject.eraseToAnyPublisher()
    }
    
    public init(url: URL, session: URLSession = .shared) {
        self.url = url
        self.session = session
    }
    
    public func connect() async throws {
        guard stateSubject.value == .disconnected else { return }
        
        stateSubject.send(.connecting)
        
        // Cancel any existing tasks/connections manually to avoid emitting a disconnected state event
        receiveTask?.cancel()
        receiveTask = nil
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        
        stateSubject.send(.connected)
        
        startReceiving()
    }
    
    public func disconnect() async {
        receiveTask?.cancel()
        receiveTask = nil
        
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        
        stateSubject.send(.disconnected)
    }
    
    public func send(_ message: String) async throws {
        guard stateSubject.value == .connected else {
            throw URLError(.notConnectedToInternet)
        }
        
        let message = URLSessionWebSocketTask.Message.string(message)
        try await webSocketTask?.send(message)
    }
    
    private func startReceiving() {
        receiveTask = Task { [weak self] in
            guard let self = self else { return }
            
            while !Task.isCancelled {
                guard let task = self.webSocketTask else { break }
                
                do {
                    let message = try await task.receive()
                    switch message {
                    case .string(let text):
                        self.messageSubject.send(text)
                    case .data:
                        // Ignore binary for this echo server use case
                        break
                    @unknown default:
                        break
                    }
                } catch {
                    // Typical closure reason or network drop, consider disconnected
                    self.stateSubject.send(.disconnected)
                    break
                }
            }
        }
    }
}