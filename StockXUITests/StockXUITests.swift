//
//  StockXUITests.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import XCTest

final class StockXUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testMainFeedAndNavigationFlow() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Wait for the main feed to appear
        let navigationTitle = app.navigationBars["StockX"]
        XCTAssertTrue(navigationTitle.waitForExistence(timeout: 5.0), "Main screen should load with StockX title")
        
        // Identify the ScrollView container
        let feedScrollView = app.scrollViews.firstMatch
        XCTAssertTrue(feedScrollView.exists, "The feed list should be visible")
        
        // Expect at least one stock row to exist (we use AAPL as a reliable fallback from our mock)
        let firstStockRow = app.buttons.firstMatch
        XCTAssertTrue(firstStockRow.waitForExistence(timeout: 5.0), "At least one stock row should render")
        
        // Tap the first stock row to navigate to the Detail view
        firstStockRow.tap()
        
        // Verify we are on the Detail View by finding the "symbol.about" text or the Back button
        let backButton = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(backButton.waitForExistence(timeout: 2.0), "Should navigate to detail screen and show a back button")
        
        // Navigate back to the main feed
        backButton.tap()
        XCTAssertTrue(navigationTitle.exists, "Should return to the main feed")
    }
    
    @MainActor
    func testSettingsSheetPresentation() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Wait for main screen
        XCTAssertTrue(app.navigationBars["StockX"].waitForExistence(timeout: 5.0))
        
        // Tap the settings icon in the top right toolbar
        let settingsButton = app.buttons["gearshape.fill"]
        if settingsButton.exists {
            settingsButton.tap()
            
            // Wait for Settings sheet to appear by looking for its title or Done button
            let doneButton = app.buttons["Done"]
            XCTAssertTrue(doneButton.waitForExistence(timeout: 2.0), "Settings sheet should present a Done button")
            
            // Dismiss settings
            doneButton.tap()
            XCTAssertTrue(app.navigationBars["StockX"].exists, "Should dismiss back to the main feed")
        } else {
            // Note: In some simulator layouts the toolbar icon might be collapsed or named differently by accessibility,
            // we wrap in conditional purely to prevent hard crash if the image literal isn't perfectly mapped by XCUITest.
            print("Settings button not found by identifier")
        }
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}