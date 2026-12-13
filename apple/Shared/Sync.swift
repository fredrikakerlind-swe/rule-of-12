import Foundation
import WatchConnectivity

/// Keeps the settings in step between the iPhone app and the Apple Watch app.
/// Each side sends its whole settings with a timestamp; the newest wins.
/// The watch app works on its own when the phone is out of reach.
@MainActor
final class Sync: NSObject, WCSessionDelegate {
    static let shared = Sync()

    private weak var store: Store?

    func start(store: Store) {
        self.store = store
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func send(_ data: Data, stamp: Double) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        #if os(iOS)
        guard session.isWatchAppInstalled else { return }
        #else
        guard session.isCompanionAppInstalled else { return }
        #endif
        try? session.updateApplicationContext(["settings": data, "stamp": stamp])
    }

    // MARK: WCSessionDelegate (called off the main thread)

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard activationState == .activated else { return }
        let context = session.receivedApplicationContext
        let data = context["settings"] as? Data
        let stamp = context["stamp"] as? Double
        Task { @MainActor in
            self.store?.sessionActivated(remote: data, stamp: stamp)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let data = applicationContext["settings"] as? Data,
              let stamp = applicationContext["stamp"] as? Double else { return }
        Task { @MainActor in
            self.store?.applyRemote(data, stamp: stamp)
        }
    }

    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        // The user switched to another watch; activate again for the new one.
        session.activate()
    }
    #endif
}
