//
//  StockXUITests.swift
//  StockXUITests
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import Testing
@testable import StockXUI

@Suite("StockXUI Tests")
struct StockXUITests {
    @Test("Module is accessible")
    func moduleVersion() {
        #expect(StockXUI.version == "1.0.0")
    }
}
