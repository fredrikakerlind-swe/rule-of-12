import SwiftUI

@main
struct PhoneApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            PhoneView()
                .environmentObject(store)
                .tint(Color(red: 0.11, green: 0.55, blue: 0.30))
        }
    }
}
