import Cocoa

// MARK: - Main Application Entry Point

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    
    // MARK: - Properties
    private var appCoordinator: AppCoordinator!
    
    // MARK: - Application Lifecycle
    
    static func main() {
        print("🌟 Starting NetSpeedMonitor main...")
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory) // Ensure it runs as a menu bar app
        app.run()
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🚀 NetSpeedMonitor AppDelegate launched!")
        setupApplication()
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        print("👋 NetSpeedMonitor terminating...")
        appCoordinator?.stop()
    }
    
    // MARK: - Private Methods
    
    private func setupApplication() {
        print("🔧 Setting up application...")
        
        // Initialize and start the app coordinator
        appCoordinator = AppCoordinator()
        appCoordinator.start()
        
        print("✅ Application setup complete")
    }
}
