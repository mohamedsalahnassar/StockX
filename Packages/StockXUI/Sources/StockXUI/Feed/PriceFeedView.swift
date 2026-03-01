//
//  PriceFeedView.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import SwiftUI
import StockXCore

public struct PriceFeedView: View {
    @Bindable var viewModel: PriceFeedViewModel
    var animation: Namespace.ID
    let onSymbolTapped: (String) -> Void
    let onSettingsTapped: () -> Void
    
    public init(
        viewModel: PriceFeedViewModel,
        animation: Namespace.ID,
        onSymbolTapped: @escaping (String) -> Void,
        onSettingsTapped: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.animation = animation
        self.onSymbolTapped = onSymbolTapped
        self.onSettingsTapped = onSettingsTapped
    }
    
    public var body: some View {
        ZStack {
            // Premium background
            #if os(iOS)
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            #else
            Color(NSColor.windowBackgroundColor).ignoresSafeArea()
            #endif
            
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.symbols) { symbol in
                        StockRowView(symbol: symbol) {
                            onSymbolTapped(symbol.id)
                        }
                        .matchedTransitionSource(id: symbol.id, in: animation)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                // Use explicit animation mapped to the exact source of truth (symbols array)
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.symbols)
            }
        }
        .navigationTitle("StockX")
        .onAppear {
            viewModel.startFeed()
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .toolbar {
            #if os(iOS)
            ToolbarItem(placement: .topBarLeading) {
                ConnectionStatusView(state: viewModel.connectionState)
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 16) {
                    Button {
                        viewModel.toggleFeed()
                    } label: {
                        Image(systemName: viewModel.isFeedActive ? "stop.circle.fill" : "play.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(viewModel.isFeedActive ? .red : .green)
                    }
                    
                    Button(action: onSettingsTapped) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.secondary)
                    }
                    .accessibilityIdentifier("settings_gear_button")
                }
            }
            #else
            ToolbarItem(placement: .automatic) {
                ConnectionStatusView(state: viewModel.connectionState)
            }
            
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 16) {
                    Button {
                        viewModel.toggleFeed()
                    } label: {
                        Image(systemName: viewModel.isFeedActive ? "stop.circle.fill" : "play.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(viewModel.isFeedActive ? .red : .green)
                    }
                    
                    Button(action: onSettingsTapped) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.secondary)
                    }
                    .accessibilityIdentifier("settings_gear_button")
                }
            }
            #endif
        }
    }
}