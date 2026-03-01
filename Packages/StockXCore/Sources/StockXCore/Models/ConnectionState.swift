//
//  ConnectionState.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Foundation

/// Defines the possible connection states for the underlying real-time feed.
public enum ConnectionState: String, Sendable, Equatable, CaseIterable {
    case disconnected = "connection.disconnected"
    case connecting = "connection.connecting"
    case connected = "connection.connected"
}