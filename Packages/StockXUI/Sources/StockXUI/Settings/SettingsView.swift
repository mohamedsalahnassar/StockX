//
//  SettingsView.swift
//  StockXUI
//
//  Created by Mohamed Nassar.
//

import SwiftUI

public struct SettingsView: View {
    
    // Binding to the shared update interval (e.g. from Networking service or App storage)
    @Binding var updateInterval: TimeInterval
    
    public init(updateInterval: Binding<TimeInterval>) {
        self._updateInterval = updateInterval
    }
    
    public var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Update Frequency")
                        Spacer()
                        Text(String(format: "%.1f sec", updateInterval))
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                    
                    Slider(value: $updateInterval, in: 0.5...5.0, step: 0.5) {
                        Text("Interval")
                    } minimumValueLabel: {
                        Text("0.5s")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    } maximumValueLabel: {
                        Text("5.0s")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Feed Configuration")
            } footer: {
                Text("Controls how often random mock price payloads are generated and sent to the Postman Echo WebSocket server.")
            }
            
            Section {
                LabeledContent("Version", value: "1.0.0 (Phase 5)")
                LabeledContent("Framework", value: "SwiftUI iOS 18 + Swift 6")
                LabeledContent("Architecture", value: "MVVM / SPM Modules")
            } header: {
                Text("About")
            }
        }
        .navigationTitle("Settings")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

#Preview {
    NavigationStack {
        SettingsView(updateInterval: .constant(2.0))
    }
}
