import SwiftUI
import UIKit

/// One tile on the launcher home screen.
/// Icons are original: SF Symbols over glassy gradients (no copied brand artwork).
struct LauncherApp: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let symbol: String
    let colors: [Color]
    /// Public URL scheme used to open the real app, if one exists.
    let urlString: String?

    static func == (lhs: LauncherApp, rhs: LauncherApp) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum LauncherData {
    static let apps: [LauncherApp] = [
        LauncherApp(name: "Phone",    symbol: "phone.fill",          colors: [.green, Color(red: 0.0, green: 0.78, blue: 0.75)],        urlString: "tel://"),
        LauncherApp(name: "Messages", symbol: "message.fill",        colors: [.green, Color(red: 0.19, green: 0.69, blue: 0.78)],        urlString: "sms:"),
        LauncherApp(name: "Mail",     symbol: "envelope.fill",       colors: [.blue, Color(red: 0.2, green: 0.75, blue: 0.95)],         urlString: "mailto:"),
        LauncherApp(name: "Safari",   symbol: "safari.fill",         colors: [Color(red: 0.2, green: 0.75, blue: 0.95), .blue],         urlString: "https://www.apple.com"),
        LauncherApp(name: "Maps",     symbol: "map.fill",            colors: [Color(red: 0.0, green: 0.78, blue: 0.75), .green],        urlString: "https://maps.apple.com"),
        LauncherApp(name: "Photos",   symbol: "photo.on.rectangle",  colors: [.orange, .pink],       urlString: "photos-redirect://"),
        LauncherApp(name: "Music",    symbol: "music.note",          colors: [.pink, .red],          urlString: "music://"),
        LauncherApp(name: "App Store",symbol: "bag.fill",            colors: [.blue, Color(red: 0.35, green: 0.34, blue: 0.84)],       urlString: "itms-apps://"),
        LauncherApp(name: "Calendar", symbol: "calendar",            colors: [.red, .orange],        urlString: "calshow://"),
        LauncherApp(name: "Notes",    symbol: "note.text",           colors: [.yellow, .orange],     urlString: "mobilenotes://"),
        LauncherApp(name: "Reminders",symbol: "list.bullet",         colors: [.orange, .yellow],     urlString: "x-apple-reminder://"),
        LauncherApp(name: "FaceTime", symbol: "video.fill",          colors: [.green, Color(red: 0.2, green: 0.75, blue: 0.95)],        urlString: "facetime://"),
        LauncherApp(name: "WhatsApp", symbol: "bubble.left.and.bubble.right.fill",   colors: [.green, Color(red: 0.19, green: 0.69, blue: 0.78)],        urlString: "whatsapp://"),
        LauncherApp(name: "YouTube",  symbol: "play.rectangle.fill", colors: [.red, .pink],          urlString: "youtube://"),
        LauncherApp(name: "Instagram",symbol: "camera.fill",         colors: [.purple, .pink],       urlString: "instagram://app"),
        LauncherApp(name: "Telegram", symbol: "paperplane.fill",     colors: [Color(red: 0.2, green: 0.75, blue: 0.95), .blue],         urlString: "tg://"),
        LauncherApp(name: "Spotify",  symbol: "music.note.list",            colors: [.green, .black],       urlString: "spotify://"),
        LauncherApp(name: "Chrome",   symbol: "globe",               colors: [.yellow, .green],      urlString: "googlechromes://"),
        LauncherApp(name: "Clock",    symbol: "clock.fill",          colors: [.black, .gray],        urlString: nil),
        LauncherApp(name: "Settings", symbol: "gearshape.fill",      colors: [.gray, .black],        urlString: UIApplication.openSettingsURLString)
    ]

    static let dockNames = ["Phone", "Safari", "Messages", "Music"]
    static var dockApps: [LauncherApp] {
        dockNames.compactMap { name in apps.first { $0.name == name } }
    }
    static var socialApps: [LauncherApp] {
        apps.filter { ["WhatsApp", "YouTube", "Instagram", "Telegram"].contains($0.name) }
    }
}

enum AppOpener {
    /// Returns false when the target app is not installed / has no public scheme.
    @discardableResult
    static func open(_ app: LauncherApp) -> Bool {
        guard let urlString = app.urlString, let url = URL(string: urlString) else { return false }
        // openSettingsURLString is always openable.
        if urlString == UIApplication.openSettingsURLString {
            UIApplication.shared.open(url)
            return true
        }
        guard UIApplication.shared.canOpenURL(url) else { return false }
        UIApplication.shared.open(url)
        return true
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
