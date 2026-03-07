//
//  ContentView.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import SwiftUI
import StockXCore
import StockXNetworking
import StockXUI

struct ContentView: View {
    let feedViewModel: PriceFeedViewModel
    let feedService: PriceFeedService
    
    @State private var navigationPath = NavigationPath()
    @State private var isSettingsPresented = false
    @State private var updateInterval: TimeInterval = 2.0
    @Namespace private var animation
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            PriceFeedView(
                viewModel: feedViewModel,
                animation: animation,
                onSymbolTapped: { symbolId in
                    navigationPath.append(symbolId)
                },
                onSettingsTapped: {
                    isSettingsPresented = true
                }
            )
            .navigationDestination(for: String.self) { symbolId in
                // O(1) dictionary lookup — no linear array scan
                if let symbol = feedViewModel.symbol(for: symbolId) {
                    let detailVM = SymbolDetailViewModel(
                        symbol: symbol,
                        pricePublisher: feedService.priceUpdatePublisher
                    )
                    SymbolDetailView(viewModel: detailVM)
                        .navigationTransition(.zoom(sourceID: symbolId, in: animation))
                } else {
                    Text(String(localized: "symbolNotFound", defaultValue: "Symbol Not Found"))
                }
            }
        }
        .sheet(isPresented: $isSettingsPresented) {
            NavigationStack {
                SettingsView(updateInterval: $updateInterval)
                    .onChange(of: updateInterval) { _, newValue in
                        feedService.updateInterval = newValue
                    }
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Done") {
                                isSettingsPresented = false
                            }
                            .accessibilityIdentifier("settings_done_button")
                        }
                    }
            }
        }
        .onOpenURL { url in
            handleDeepLink(url)
        }
    }
    
    private func handleDeepLink(_ url: URL) {
        // Expected format: stockx://symbol/{TICKER}
        guard url.scheme == "stockx",
              url.host == "symbol",
              let symbolId = url.pathComponents.last,
              !symbolId.isEmpty else {
            return
        }
        
        // O(1) dictionary lookup — no linear array scan
        if feedViewModel.symbol(for: symbolId) != nil {
            // Push to path if not already there, or reset path and push
            navigationPath = NavigationPath()
            navigationPath.append(symbolId)
        }
    }
}