//
//  SettingsView.swift
//  StockX
//
//  Created by Mohamed Nassar on 28/02/2026.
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
                        Text("Update Frequency", bundle: .module)
                        Spacer()
                        Text("\(updateInterval, specifier: "%.1f") ") + Text("sec", bundle: .module)
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                    
                    Slider(value: $updateInterval, in: 0.5...5.0, step: 0.5) {
                        Text("Interval", bundle: .module)
                    } minimumValueLabel: {
                        Text("0.5s", bundle: .module)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    } maximumValueLabel: {
                        Text("5.0s", bundle: .module)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Feed Configuration", bundle: .module)
            } footer: {
                Text("Controls how often random mock price payloads are generated and sent to the Postman Echo WebSocket server.", bundle: .module)
            }
            
            Section {
                LabeledContent {
                    Text("1.0.0 (Phase 5)", bundle: .module)
                } label: { Text("Version", bundle: .module) }
                
                LabeledContent {
                    Text("SwiftUI iOS 18 + Swift 6", bundle: .module)
                } label: { Text("Framework", bundle: .module) }
                
                LabeledContent {
                    Text("MVVM / SPM Modules", bundle: .module)
                } label: { Text("Architecture", bundle: .module) }
                
            } header: {
                Text("About", bundle: .module)
            }
            
            Section {
                Button(action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    LabeledContent {
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } label: {
                        Text("Language", bundle: .module)
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .navigationTitle(Text("Settings", bundle: .module))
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