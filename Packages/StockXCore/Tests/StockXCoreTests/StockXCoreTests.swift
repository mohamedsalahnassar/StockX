//
//  StockXCoreTests.swift
//  StockXCoreTests
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXCore

@Suite("StockXCore Tests")
struct StockXCoreTests {
    @Test("Module is accessible")
    func moduleVersion() {
        #expect(StockXCore.version == "1.0.0")
    }
}
