import SwiftUI
import Photos
import CoreLocation
import UserNotifications

/// Explains every permission the app asks for, and lets the user grant them.
/// Only permissions for features that actually exist are requested:
/// Photo Library (wallpaper), Location (weather widget city),
/// Notifications (optional reminder widget). No Contacts permission is used.
/// iOS 14 compatible (NavigationView, presentationMode).
struct PermissionsView: View {
    @Environment(\.presentationMode) private var presentationMode
    @State private var photoStatus = PHPhotoLibrary.authorizationStatus()
    @State private var notifStatus: UNAuthorizationStatus = .notDetermined
    @ObservedObject var location: LocationManager

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Why these permissions?")) {
                    Text("iOS apps can only use features you allow. This launcher asks for just three, and everything works without them too - widgets simply show less.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                permissionRow(
                    icon: "photo.fill", color: .pink,
                    title: "Photo Library",
                    detail: "Choose your own wallpaper from your photos.",
                    granted: photoStatus == .authorized || photoStatus == .limited
                ) {
                    PHPhotoLibrary.requestAuthorization { status in
                        DispatchQueue.main.async { photoStatus = status }
                    }
                }

                permissionRow(
                    icon: "location.fill", color: .blue,
                    title: "Location (When In Use)",
                    detail: "Show your city name on the weather widget. Location never leaves the phone in this app.",
                    granted: location.isAuthorized
                ) {
                    location.requestPermission()
                }

                permissionRow(
                    icon: "bell.fill", color: .orange,
                    title: "Notifications",
                    detail: "Optional reminder widget alerts from this app.",
                    granted: notifStatus == .authorized
                ) {
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in
                        refreshNotifStatus()
                    }
                }

                Section {
                    Button("Open iOS Settings for this app") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }
            .navigationBarTitle("Permissions", displayMode: .inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
            .onAppear { refreshNotifStatus() }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func refreshNotifStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async { notifStatus = settings.authorizationStatus }
        }
    }

    private func permissionRow(icon: String, color: Color, title: String, detail: String,
                               granted: Bool, action: @escaping () -> Void) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 42, height: 42)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(color))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(detail).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            if granted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title3)
            } else {
                Button(action: action) {
                    Text("Allow")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.blue))
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.vertical, 4)
    }
}

/// Simple location helper for the weather widget (city name only).
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var city: String = "Weather"
    @Published var isAuthorized: Bool = false
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        updateAuth(manager.authorizationStatus)
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    private func updateAuth(_ status: CLAuthorizationStatus) {
        isAuthorized = (status == .authorizedWhenInUse || status == .authorizedAlways)
        if isAuthorized { manager.requestLocation() }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        updateAuth(manager.authorizationStatus)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        CLGeocoder().reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            if let name = placemarks?.first?.locality {
                DispatchQueue.main.async { self?.city = name }
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Widget keeps its placeholder text; nothing to do.
    }
}
