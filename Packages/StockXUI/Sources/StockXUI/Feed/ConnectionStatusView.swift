//
//  ConnectionStatusView.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
//

import SwiftUI
import StockXCore

public struct ConnectionStatusView: View {
    let state: ConnectionState
    
    @State private var isPulsing = false
    
    public init(state: ConnectionState) {
        self.state = state
    }
    
    public var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
                .shadow(color: statusColor.opacity(0.5), radius: isPulsing ? 4 : 0)
                .scaleEffect(isPulsing ? 1.2 : 1.0)
            
            Text(localizedState)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(statusColor)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
        .fixedSize(horizontal: true, vertical: false)
        .onChange(of: state, initial: true) { _, newValue in
            withAnimation(newValue == .connected ? .easeInOut(duration: 0.8).repeatForever(autoreverses: true) : .default) {
                isPulsing = (newValue == .connected)
            }
        }
    }
    
    private var statusColor: Color {
        switch state {
        case .connected: return .green
        case .connecting: return .orange
        case .disconnected: return .red
        }
    }
    
    private var localizedState: String {
        switch state {
        case .disconnected: return String(localized: "connection.disconnected", defaultValue: "Disconnected", bundle: .module)
        case .connecting: return String(localized: "connection.connecting", defaultValue: "Connecting", bundle: .module)
        case .connected: return String(localized: "connection.connected", defaultValue: "Connected", bundle: .module)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ConnectionStatusView(state: .connected)
        ConnectionStatusView(state: .connecting)
        ConnectionStatusView(state: .disconnected)
    }
    .padding()
    .background(Color.black.opacity(0.8))
}