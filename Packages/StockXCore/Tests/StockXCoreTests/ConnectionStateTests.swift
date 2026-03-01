//
//  ConnectionStateTests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXCore

struct ConnectionStateTests {
    
    @Test("ConnectionState enum has correct semantic raw values")
    func testConnectionStateValues() {
        #expect(ConnectionState.disconnected.rawValue == "connection.disconnected")
        #expect(ConnectionState.connecting.rawValue == "connection.connecting")
        #expect(ConnectionState.connected.rawValue == "connection.connected")
    }
}
