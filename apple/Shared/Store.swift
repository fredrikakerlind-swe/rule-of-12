import SwiftUI

/// Holds the settings, saves them on every change, syncs them with the
/// other device and computes the result.
@MainActor
final class Store: ObservableObject {
    @Published var s: ChipSettings {
        didSet { changed() }
    }
    /// A club the player tapped in the club list; nil shows the recommendation.
    @Published var picked: String?
    /// The page shown in the watch's vertical pager.
    @Published var page = 0

    private static let key = "rule12.settings"
    private static let stampKey = "rule12.stamp"

    /// When the settings last changed, on this device or the other.
    private var stamp: Double
    private var applyingRemote = false

    init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: Store.key),
           let saved = try? JSONDecoder().decode(ChipSettings.self, from: data) {
            s = saved
        } else {
            s = ChipSettings()
        }
        stamp = defaults.double(forKey: Store.stampKey)
        Sync.shared.start(store: self)
    }

    var result: ChipResult { Rule12.compute(s, picked: picked) }
    var fmt: Fmt { Fmt(s: s) }

    func togglePick(_ key: String) {
        let r = result
        if picked == key || r.recommended?.id == key {
            picked = nil
        } else {
            picked = key
        }
        page = 0
    }

    func reset() {
        picked = nil
        s = ChipSettings()
    }

    // MARK: Saving and syncing

    private func changed() {
        guard let data = try? JSONEncoder().encode(s) else { return }
        UserDefaults.standard.set(data, forKey: Store.key)
        if applyingRemote { return }
        stamp = Date().timeIntervalSince1970
        UserDefaults.standard.set(stamp, forKey: Store.stampKey)
        Sync.shared.send(data, stamp: stamp)
    }

    /// Settings from the other device; used only if they are newer than ours.
    func applyRemote(_ data: Data, stamp remote: Double) {
        guard remote > stamp,
              let incoming = try? JSONDecoder().decode(ChipSettings.self, from: data) else { return }
        applyingRemote = true
        stamp = remote
        UserDefaults.standard.set(stamp, forKey: Store.stampKey)
        s = incoming
        applyingRemote = false
    }

    /// On launch: take the other device's settings if newer, otherwise send ours.
    func sessionActivated(remote data: Data?, stamp remote: Double?) {
        if let data, let remote, remote > stamp {
            applyRemote(data, stamp: remote)
        } else if stamp > 0, let ours = try? JSONEncoder().encode(s) {
            Sync.shared.send(ours, stamp: stamp)
        }
    }
}
