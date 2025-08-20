import Foundation
import Cocoa

// MARK: - Application Coordinator

class AppCoordinator: SpeedMonitorDelegate {
    
    // MARK: - Properties
    private let speedMonitorService: SpeedMonitorServiceProtocol
    private let preferencesService: PreferencesServiceProtocol
    private let statusBarController: StatusBarController
    
    // MARK: - Initialization
    
    init() {
        // Initialize services
        let speedService = SpeedMonitorService()
        self.speedMonitorService = speedService
        self.preferencesService = PreferencesService()
        
        // Initialize UI controller
        self.statusBarController = StatusBarController(
            speedMonitorService: speedMonitorService,
            preferencesService: preferencesService
        )
        
        // Set up delegation after initialization
        speedService.delegate = self
    }
    
    // MARK: - Public Methods
    
    func start() {
        print("🚀 AppCoordinator starting...")
        
        // Start monitoring
        statusBarController.startMonitoring()
        
        // Show welcome message after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.statusBarController.showWelcomeMessage()
        }
        
        print("✅ AppCoordinator started successfully")
    }
    
    func stop() {
        print("🛑 AppCoordinator stopping...")
        statusBarController.stopMonitoring()
    }
    
    // MARK: - SpeedMonitorDelegate
    
    func speedMonitor(_ monitor: SpeedMonitorServiceProtocol, didUpdateSpeed stats: SpeedStats) {
        // The StatusBarController will handle UI updates through its timer
        // This delegate method can be used for additional processing if needed
    }
    
    func speedMonitor(_ monitor: SpeedMonitorServiceProtocol, didEncounterError error: Error) {
        DispatchQueue.main.async {
            self.handleMonitoringError(error)
        }
    }
    
    // MARK: - Private Methods
    
    private func handleMonitoringError(_ error: Error) {
        print("❌ Monitoring error: \(error.localizedDescription)")
        
        let alert = NSAlert()
        alert.messageText = "Network Monitoring Error"
        alert.informativeText = "Failed to monitor network speed: \(error.localizedDescription)"
        
        if let networkError = error as? NetworkError {
            alert.informativeText += "\n\n\(networkError.recoverySuggestion ?? "")"
        }
        
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}
