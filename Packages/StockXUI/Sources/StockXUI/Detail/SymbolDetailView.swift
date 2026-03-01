//
//  SymbolDetailView.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import SwiftUI
import StockXCore

public struct SymbolDetailView: View {
    let viewModel: SymbolDetailViewModel
    
    @State private var flashTrigger = 0
    @State private var lastPrice: Double = 0
    
    public init(viewModel: SymbolDetailViewModel) {
        self.viewModel = viewModel
        self._lastPrice = State(initialValue: viewModel.symbol.currentPrice)
    }
    
    public var body: some View {
        ZStack {
            // Elegant background matching system
            #if os(iOS)
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            #else
            Color(NSColor.windowBackgroundColor).ignoresSafeArea()
            #endif
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header Price Block
                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.symbol.name)
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(String(format: "$%.2f", viewModel.symbol.currentPrice))
                                .font(.system(size: 54, weight: .bold, design: .rounded))
                                .contentTransition(.numericText()) // Smooth number rolling
                            
                            Image(systemName: directionIcon)
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundColor(directionColor)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .phaseAnimator([0, 1], trigger: flashTrigger) { content, phase in
                        content
                            .overlay {
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .fill(flashColor(for: phase))
                                    .opacity(phase == 1 ? 0.1 : 0)
                            }
                    } animation: { _ in
                        Animation.easeOut(duration: 1.0)
                    }
                    
                    // Description Block
                    VStack(alignment: .leading, spacing: 12) {
                        Text(String(localized: "symbol.about", defaultValue: "About", bundle: .module))
                            .font(.title3.bold())
                        
                        Text(viewModel.symbol.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .padding()
            }
        }
        .navigationTitle(viewModel.symbol.id)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onChange(of: viewModel.symbol.currentPrice) { oldPrice, newPrice in
            if oldPrice != newPrice {
                flashTrigger += 1
            }
        }
    }
    
    // MARK: - Helpers
    
    private var directionIcon: String {
        switch viewModel.symbol.priceDirection {
        case .up: return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .unchanged: return "minus"
        }
    }
    
    private var directionColor: Color {
        switch viewModel.symbol.priceDirection {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .secondary
        }
    }
    
    private func flashColor(for phase: Int) -> Color {
        guard phase == 1 else { return .clear }
        switch viewModel.symbol.priceDirection {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .clear
        }
    }
}