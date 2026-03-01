//
//  StockRowView.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import SwiftUI
import StockXCore

public struct StockRowView: View {
    let symbol: StockSymbol
    let onTap: () -> Void
    
    // State to trigger the flash phase animator
    @State private var flashTrigger = 0
    @State private var lastPrice: Double = 0
    
    public init(symbol: StockSymbol, onTap: @escaping () -> Void) {
        self.symbol = symbol
        self.onTap = onTap
        self._lastPrice = State(initialValue: symbol.currentPrice)
    }
    
    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Left Side: Ticker & Name
                VStack(alignment: .leading, spacing: 4) {
                    Text(symbol.id)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(symbol.name)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Right Side: Price & Indicator
                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "$%.2f", symbol.currentPrice))
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: directionIcon)
                        Text(directionText)
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(directionColor)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .phaseAnimator([0, 1], trigger: flashTrigger) { content, phase in
                // Flash animation effect
                content
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(flashColor(for: phase))
                            .opacity(phase == 1 ? 0.15 : 0)
                    }
            } animation: { _ in
                // Quick flash duration
                Animation.easeOut(duration: 1.0)
            }
        }
        .buttonStyle(RowButtonStyle())
        .onChange(of: symbol.currentPrice) { oldPrice, newPrice in
            if oldPrice != newPrice {
                flashTrigger += 1
            }
        }
    }
    
    // MARK: - Helpers
    
    private var directionIcon: String {
        switch symbol.priceDirection {
        case .up: return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .unchanged: return "minus"
        }
    }
    
    private var directionText: String {
        switch symbol.priceDirection {
        case .up: return String(localized: "stock.up", defaultValue: "Up", bundle: .module)
        case .down: return String(localized: "stock.down", defaultValue: "Down", bundle: .module)
        case .unchanged: return String(localized: "stock.hold", defaultValue: "Hold", bundle: .module)
        }
    }
    
    private var directionColor: Color {
        switch symbol.priceDirection {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .secondary
        }
    }
    
    private func flashColor(for phase: Int) -> Color {
        guard phase == 1 else { return .clear }
        switch symbol.priceDirection {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .clear
        }
    }
}

// Custom button style for premium tap micro-interaction
private struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.interactiveSpring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        Color.blue.opacity(0.1).ignoresSafeArea()
        StockRowView(
            symbol: StockSymbol(id: "AAPL", name: "Apple Inc.", description: "Desc", currentPrice: 150.0, priceDirection: .up),
            onTap: {}
        )
        .padding()
    }
}