//
//  StockXNetworkingTests.swift
//  StockXNetworkingTests
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXNetworking

@Suite("StockXNetworking Tests")
struct StockXNetworkingTests {
    @Test("Module is accessible")
    func moduleVersion() {
        #expect(StockXNetworking.version == "1.0.0")
    }
}
