import SwiftUI

/// Holds the settings, saves them on every change and computes the result.
@MainActor
final class Store: ObservableObject {
    @Published var s: ChipSettings {
        didSet { save() }
    }
    /// A club the player tapped in the club list; nil shows the recommendation.
    @Published var picked: String?
    /// The page shown in the vertical pager.
    @Published var page = 0

    private static let key = "rule12.settings"

    init() {
        if let data = UserDefaults.standard.data(forKey: Store.key),
           let saved = try? JSONDecoder().decode(ChipSettings.self, from: data) {
            s = saved
        } else {
            s = ChipSettings()
        }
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

    private func save() {
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: Store.key)
        }
    }
}
