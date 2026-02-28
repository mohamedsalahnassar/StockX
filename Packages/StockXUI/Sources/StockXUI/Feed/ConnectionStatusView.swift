//
//  ConnectionStatusView.swift
//  StockXUI
//
//  Created by Mohamed Nassar.
//

import SwiftUI
import StockXCore

public struct ConnectionStatusView: View {
    let stateString: String
    
    @State private var isPulsing = false
    
    public init(stateString: String) {
        self.stateString = stateString
    }
    
    public var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
                .shadow(color: statusColor.opacity(0.5), radius: isPulsing ? 4 : 0)
                .scaleEffect(isPulsing ? 1.2 : 1.0)
            
            Text(stateString)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(statusColor)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
        .fixedSize(horizontal: true, vertical: false)
        .onChange(of: stateString, initial: true) { _, newValue in
            withAnimation(newValue == "Connected" ? .easeInOut(duration: 0.8).repeatForever(autoreverses: true) : .default) {
                isPulsing = (newValue == "Connected")
            }
        }
    }
    
    private var statusColor: Color {
        switch stateString {
        case "Connected": return .green
        case "Connecting": return .orange
        case "Disconnected": return .red
        default: return .secondary
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ConnectionStatusView(stateString: "Connected")
        ConnectionStatusView(stateString: "Connecting")
        ConnectionStatusView(stateString: "Disconnected")
    }
    .padding()
    .background(Color.black.opacity(0.8))
}
