//
//  ContentView.swift
//  NetSpeedMonitor
//
//  Created by Kamal Ayman on 20/08/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var downloadSpeed: Double = 0.0
    @State private var uploadSpeed: Double = 0.0
    @State private var isMonitoring = false
    
    var body: some View {
        VStack(spacing: 20) {
            // App Icon and Title
            VStack {
                Image(systemName: "speedometer")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                
                Text("NetSpeedMonitor")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Real-time Network Speed Monitor")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            // Speed Display
            VStack(spacing: 15) {
                HStack {
                    Label("Download", systemImage: "arrow.down.circle.fill")
                        .foregroundColor(.green)
                    Spacer()
                    Text(formatSpeed(downloadSpeed))
                        .font(.monospaced(.body)())
                        .fontWeight(.medium)
                }
                
                HStack {
                    Label("Upload", systemImage: "arrow.up.circle.fill")
                        .foregroundColor(.orange)
                    Spacer()
                    Text(formatSpeed(uploadSpeed))
                        .font(.monospaced(.body)())
                        .fontWeight(.medium)
                }
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .cornerRadius(10)
            
            // Status
            HStack {
                Circle()
                    .fill(isMonitoring ? Color.green : Color.red)
                    .frame(width: 10, height: 10)
                
                Text(isMonitoring ? "Monitoring Active" : "Monitoring Inactive")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Info Text
            Text("This app runs in the menu bar. You can close this window.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(30)
        .frame(minWidth: 300, minHeight: 350)
        .onAppear {
            // Simulate monitoring for preview
            isMonitoring = true
        }
    }
    
    private func formatSpeed(_ bytesPerSecond: Double) -> String {
        if bytesPerSecond < 1024 {
            return String(format: "%.0f B/s", bytesPerSecond)
        } else if bytesPerSecond < 1024 * 1024 {
            return String(format: "%.1f KB/s", bytesPerSecond / 1024)
        } else if bytesPerSecond < 1024 * 1024 * 1024 {
            return String(format: "%.1f MB/s", bytesPerSecond / (1024 * 1024))
        } else {
            return String(format: "%.2f GB/s", bytesPerSecond / (1024 * 1024 * 1024))
        }
    }
}

#Preview {
    ContentView()
}
