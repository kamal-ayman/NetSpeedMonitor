import Cocoa
import Foundation

// MARK: - Application Coordinator

class AppCoordinator {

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

        // StatusBarController sets itself as delegate in its initializer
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
}
