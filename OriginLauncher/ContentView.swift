import SwiftUI
import UIKit

/// A launcher-style home screen that lives inside the app.
/// NOTE: iOS does not allow replacing the real Home Screen like Android launchers.
/// This screen mimics that experience and opens other apps via public URL schemes.
/// Written against the iOS 14 baseline for maximum compatibility
/// (minimum iOS 14; newer iOS versions run it via backward compatibility).
struct ContentView: View {
    @StateObject private var location = LocationManager()
    @State private var page = 0
    @State private var searchText = ""
    @State private var isEditing = false
    @State private var showPermissions = false
    @State private var showQuickToggles = false
    @State private var showFolder = false
    @State private var showWallpaperPicker = false
    @State private var alertMessage: String?
    @State private var wallpaper: UIImage?
    @State private var now = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var filteredApps: [LauncherApp] {
        searchText.isEmpty ? LauncherData.apps
            : LauncherData.apps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ZStack {
            background
            VStack(spacing: 14) {
                islandPill
                clockWidget
                widgetRow
                searchPill
                if searchText.isEmpty {
                    pages
                    pageDots
                } else {
                    appGrid(filteredApps)
                    Spacer()
                }
                dock
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 10)
        }
        .preferredColorScheme(.dark)
        .onReceive(timer) { now = $0 }
        .sheet(isPresented: $showPermissions) { PermissionsView(location: location) }
        .sheet(isPresented: $showQuickToggles) { QuickTogglesView() }
        .sheet(isPresented: $showFolder) { folderSheet }
        .sheet(isPresented: $showWallpaperPicker) {
            ImagePicker(image: $wallpaper)
        }
        .alert(isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Alert(title: Text("App nahi khula"),
                  message: Text(alertMessage ?? ""),
                  dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Date formatting (iOS 14 compatible)

    private var timeString: String {
        let f = DateFormatter(); f.timeStyle = .short; f.dateStyle = .none
        return f.string(from: now)
    }
    private var dateString: String {
        let f = DateFormatter(); f.dateFormat = "EEEE, d MMMM"
        return f.string(from: now)
    }

    // MARK: - Background (wallpaper or original gradient)

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.34, blue: 0.84), .purple, Color.pink.opacity(0.85), Color.orange.opacity(0.7)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            if let wallpaper = wallpaper {
                Image(uiImage: wallpaper).resizable().scaledToFill()
                Color.black.opacity(0.25)
            }
            Circle().fill(Color.white.opacity(0.18)).frame(width: 260).blur(radius: 60)
                .offset(x: -130, y: -280)
            Circle().fill(Color(red: 0.2, green: 0.75, blue: 0.95).opacity(0.25)).frame(width: 220).blur(radius: 60)
                .offset(x: 140, y: 260)
        }
        .edgesIgnoringSafeArea(.all)
    }

    private func glassCard(radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color.white.opacity(0.16))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(Color.white.opacity(0.28), lineWidth: 1))
    }

    // MARK: - Island pill (dynamic-island-style status pill)

    private var islandPill: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
            Text(timeString).fontWeight(.semibold)
            Divider().frame(height: 14)
            Image(systemName: batterySymbol)
            Text("\(batteryPercent)%").fontWeight(.semibold)
            Button(action: { showQuickToggles = true }) {
                Image(systemName: "switch.2")
            }
            .accessibilityLabel(Text("Quick toggles"))
        }
        .font(.subheadline)
        .foregroundColor(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 9)
        .background(Capsule().fill(Color.black.opacity(0.45)))
        .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.25), radius: 12, y: 6)
    }

    private var batteryPercent: Int {
        let level = UIDevice.current.batteryLevel
        return level < 0 ? 100 : Int(level * 100)
    }
    private var batterySymbol: String {
        switch batteryPercent {
        case ..<15: return "battery.0"
        case ..<40: return "battery.25"
        case ..<70: return "battery.50"
        case ..<95: return "battery.75"
        default: return "battery.100"
        }
    }

    // MARK: - Widgets

    private var clockWidget: some View {
        VStack(spacing: 2) {
            Text(dateString)
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color.white.opacity(0.85))
            Text(timeString)
                .font(.system(size: 68, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.2), radius: 8, y: 4)
        }
    }

    private var widgetRow: some View {
        HStack(spacing: 12) {
            widgetCard(icon: "cloud.sun.fill", title: location.city, value: "28°", subtitle: "Sunny - placeholder")
            widgetCard(icon: batterySymbol, title: "Battery", value: "\(batteryPercent)%", subtitle: "This iPhone")
            VStack(spacing: 10) {
                Button(action: { showWallpaperPicker = true }) {
                    Label("Wallpaper", systemImage: "photo.fill")
                        .font(.caption.weight(.semibold))
                }
                Button(action: { showPermissions = true }) {
                    Label("Permissions", systemImage: "lock.shield.fill")
                        .font(.caption.weight(.semibold))
                }
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { isEditing.toggle() }
                }) {
                    Label(isEditing ? "Done" : "Edit", systemImage: isEditing ? "checkmark" : "pencil")
                        .font(.caption.weight(.semibold))
                }
            }
            .foregroundColor(.white)
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(glassCard(radius: 24))
        }
    }

    private func widgetCard(icon: String, title: String, value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                Text(title).font(.caption.weight(.semibold)).lineLimit(1)
            }
            .foregroundColor(Color.white.opacity(0.9))
            Text(value).font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text(subtitle).font(.caption2).foregroundColor(Color.white.opacity(0.75))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(glassCard(radius: 24))
    }

    // MARK: - Search

    private var searchPill: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
            TextField("Search apps", text: $searchText)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) { Image(systemName: "xmark.circle.fill") }
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(Capsule().fill(Color.white.opacity(0.18)))
        .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
    }

    // MARK: - Pages, grid, dock

    private var pages: some View {
        let chunks = LauncherData.apps.chunked(into: 16)
        return TabView(selection: $page) {
            ForEach(Array(chunks.enumerated()), id: \.offset) { index, chunk in
                VStack {
                    appGrid(chunk, showFolderTile: index == 0)
                    Spacer()
                }
                .tag(index)
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .frame(maxHeight: .infinity)
    }

    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(0..<LauncherData.apps.chunked(into: 16).count, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(index == page ? 1 : 0.4))
                    .frame(width: 7, height: 7)
            }
        }
    }

    private func appGrid(_ apps: [LauncherApp], showFolderTile: Bool = false) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 4), spacing: 20) {
            ForEach(apps) { app in
                AppIconView(app: app, isEditing: isEditing) { open(app) }
            }
            if showFolderTile {
                folderTile
            }
        }
        .padding(.top, 6)
    }

    private var folderTile: some View {
        Button(action: { showFolder = true }) {
            VStack(spacing: 6) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 4) {
                    ForEach(LauncherData.socialApps) { app in
                        Image(systemName: app.symbol)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 24, height: 24)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(LinearGradient(colors: app.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                            )
                    }
                }
                .padding(7)
                .frame(width: 62, height: 62)
                .background(RoundedRectangle(cornerRadius: 19, style: .continuous)
                    .fill(Color.white.opacity(0.22)))
                .overlay(RoundedRectangle(cornerRadius: 19, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1))
                Text("Social").font(.caption2.weight(.medium)).foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.35), radius: 3, y: 1)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var folderSheet: some View {
        NavigationView {
            ZStack {
                LinearGradient(colors: [Color(red: 0.35, green: 0.34, blue: 0.84), .purple], startPoint: .top, endPoint: .bottom)
                    .edgesIgnoringSafeArea(.all)
                VStack {
                    appGrid(LauncherData.socialApps)
                    Spacer()
                }
                .padding()
            }
            .navigationBarTitle("Social", displayMode: .inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var dock: some View {
        HStack(spacing: 26) {
            ForEach(LauncherData.dockApps) { app in
                AppIconView(app: app, isEditing: isEditing, showLabel: false) { open(app) }
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .background(glassCard(radius: 30))
        .shadow(color: Color.black.opacity(0.25), radius: 16, y: 8)
    }

    private func open(_ app: LauncherApp) {
        if isEditing { return }
        if !AppOpener.open(app) {
            alertMessage = "\(app.name) is iPhone par installed nahi lagta, ya iOS use bahar se kholne ki permission nahi deta. App ko normal Home Screen se khol lo."
        }
    }
}

/// Curved glass-style icon tile: squircle gradient, top gloss, soft shadow.
struct AppIconView: View {
    let app: LauncherApp
    var isEditing: Bool = false
    var showLabel: Bool = true
    let action: () -> Void
    @State private var jiggle = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .fill(LinearGradient(colors: app.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .fill(LinearGradient(colors: [Color.white.opacity(0.45), Color.clear],
                                             startPoint: .top, endPoint: .center))
                    Image(systemName: app.symbol)
                        .font(.system(size: 27, weight: .semibold))
                        .foregroundColor(.white)
                        .shadow(color: Color.black.opacity(0.25), radius: 3, y: 2)
                }
                .frame(width: 62, height: 62)
                .overlay(RoundedRectangle(cornerRadius: 19, style: .continuous)
                    .stroke(Color.white.opacity(0.4), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.28), radius: 8, y: 5)

                if showLabel {
                    Text(app.name)
                        .font(.caption2.weight(.medium))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .shadow(color: Color.black.opacity(0.4), radius: 3, y: 1)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .rotationEffect(.degrees(isEditing && jiggle ? 2.2 : (isEditing ? -2.2 : 0)))
        .animation(isEditing
                   ? Animation.easeInOut(duration: 0.14).repeatForever(autoreverses: true)
                   : .default, value: jiggle)
        .onAppear { jiggle = true }
        .contextMenu {
            Button(action: action) { Label("Open \(app.name)", systemImage: "arrow.up.forward.square") }
            Button(action: {}) { Label("Launcher icon (original design)", systemImage: "info.circle") }
        }
    }
}

/// Wallpaper picker (UIImagePickerController wrapper, iOS 14 compatible).
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.presentationMode.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

/// Control-center-style toggles. iOS does not let apps switch Wi-Fi/Bluetooth/
/// Airplane Mode directly, so these are visual + a shortcut to Settings.
struct QuickTogglesView: View {
    @Environment(\.presentationMode) private var presentationMode
    @State private var wifi = true
    @State private var bluetooth = true
    @State private var airplane = false
    @State private var focus = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Quick toggles (visual)")) {
                    Toggle(isOn: $wifi) { Label("Wi-Fi", systemImage: "wifi") }
                    Toggle(isOn: $bluetooth) { Label("Bluetooth", systemImage: "antenna.radiowaves.left.and.right") }
                    Toggle(isOn: $airplane) { Label("Airplane Mode", systemImage: "airplane") }
                    Toggle(isOn: $focus) { Label("Focus", systemImage: "moon.fill") }
                }
                Section {
                    Text("iOS kisi app ko Wi-Fi/Bluetooth/Airplane Mode khud se on-off karne nahi deta. Asli setting badalne ke liye iPhone ka Control Center ya Settings use karo.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }
            .navigationBarTitle("Quick Toggles", displayMode: .inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView() }
}
