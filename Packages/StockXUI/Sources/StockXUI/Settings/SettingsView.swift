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
                        Text(String(localized: "settings.updateFrequency", defaultValue: "Update Frequency", bundle: .module))
                        Spacer()
                        Text("\(updateInterval, specifier: "%.1f") ") + Text(String(localized: "settings.sec", defaultValue: "sec", bundle: .module))
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                    
                    Slider(value: $updateInterval, in: 0.5...5.0, step: 0.5) {
                        Text(String(localized: "settings.interval", defaultValue: "Interval", bundle: .module))
                    } minimumValueLabel: {
                        Text(String(localized: "settings.interval.0.5s", defaultValue: "0.5s", bundle: .module))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    } maximumValueLabel: {
                        Text(String(localized: "settings.interval.5.0s", defaultValue: "5.0s", bundle: .module))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text(String(localized: "settings.feedConfiguration", defaultValue: "Feed Configuration", bundle: .module))
            } footer: {
                Text(String(localized: "settings.feedConfiguration.description", defaultValue: "Controls how often random mock price payloads are generated and sent to the Postman Echo WebSocket server.", bundle: .module))
            }
            
            Section {
                LabeledContent {
                    Text(String(localized: "settings.version.value", defaultValue: "1.0.0 (Phase 5)", bundle: .module))
                } label: { Text(String(localized: "settings.version", defaultValue: "Version", bundle: .module)) }
                
                LabeledContent {
                    Text(String(localized: "settings.framework.value", defaultValue: "SwiftUI iOS 18 + Swift 6", bundle: .module))
                } label: { Text(String(localized: "settings.framework", defaultValue: "Framework", bundle: .module)) }
                
                LabeledContent {
                    Text(String(localized: "settings.architecture.value", defaultValue: "MVVM / SPM Modules", bundle: .module))
                } label: { Text(String(localized: "settings.architecture", defaultValue: "Architecture", bundle: .module)) }
                
            } header: {
                Text(String(localized: "settings.about", defaultValue: "About", bundle: .module))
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
                        Text(String(localized: "settings.language", defaultValue: "Language", bundle: .module))
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .navigationTitle(Text(String(localized: "settings.title", defaultValue: "Settings", bundle: .module)))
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