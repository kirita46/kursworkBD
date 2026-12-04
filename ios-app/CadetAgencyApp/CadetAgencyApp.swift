// xcode: set sdk=iOS

import SwiftUI

enum DemoMode {
    static var enabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-demo")
    }

    static var initialTab: String {
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-tab"), index + 1 < args.count {
            return args[index + 1]
        }
        return "data"
    }

    static var initialEntity: String? {
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-entity"), index + 1 < args.count {
            return args[index + 1]
        }
        return nil
    }

    static var showAudit: Bool {
        ProcessInfo.processInfo.arguments.contains("-audit")
    }
}

@main
struct CadetAgencyApp: App {
    @StateObject private var session = SessionStore()
    @AppStorage("fontScale") private var fontScale: Double = 1.0
    @AppStorage("appTheme") private var appTheme: String = "system"

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .environment(\.dynamicTypeSize, dynamicType(for: fontScale))
                .preferredColorScheme(colorScheme(for: appTheme))
        }
    }

    private func colorScheme(for theme: String) -> ColorScheme? {
        switch theme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    private func dynamicType(for scale: Double) -> DynamicTypeSize {
        switch scale {
        case ..<0.9: return .small
        case ..<1.0: return .medium
        case ..<1.1: return .large
        case ..<1.25: return .xLarge
        case ..<1.4: return .xxLarge
        default: return .xxxLarge
        }
    }
}
