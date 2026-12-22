# Origin Launcher (iPhone ke liye)

Ek launcher-style home screen app, vivo OriginOS 6 ke design se **inspired**
(glassy curved icons, island pill, bade clock widget, floating dock) —
lekin saare icons aur design **original** hain, vivo ke proprietary icons/assets
copy nahi kiye gaye.

## Ek zaroori baat pehle samajh lo

**iOS, Android ki tarah default Home Screen launcher badalne nahi deta.**
Ye app apne andar ek launcher jaisi home screen dikhati hai. Icon tap karne par
asli app public URL scheme se khulta hai (Phone, Messages, WhatsApp, YouTube
jaise apps). Jo app installed nahi hai ya jiska public scheme nahi hai
(jaise Clock), us par ek pyara sa alert aayega.
Wi-Fi/Bluetooth/Airplane Mode ke toggles sirf visual hain — iOS kisi app ko ye
khud se on/off karne nahi deta.

## iOS version support

- **Minimum: iOS 14.0** (deployment target 14.0 set hai).
- Code iOS 14 baseline par likha hai — koi iOS 15/16/17-only API bina guard ke
  use nahi hui, taaki purane iPhone par bhi chale.
- iOS 15, 16, 17, 18 aur aage ke versions (iOS 27 tak) par ye Apple ki backward
  compatibility ki wajah se chalna chahiye. iOS 27 aaj test nahi ho sakta, isliye
  uski guarantee nahi di ja sakti — lekin iOS 14 baseline hi sabse zyada
  forward-compatible tareeka hai.
- Tumhara iPhone 13 aaram se chalega.

## Features

- Island pill (time + asli battery % + quick toggles button)
- Bada clock/date widget (live)
- Weather-style widget (location permission mile toh sheher ka naam asli;
  temperature abhi placeholder hai — weather API key lagane par asli hoga)
- Battery widget (asli battery level)
- Search pill — apps filter hote hain
- 4-column icon grid, swipe wale pages, page dots
- Social folder (long-press menu bhi hai har icon par)
- Floating glass dock (Phone, Safari, Messages, Music)
- Edit mode — icons jiggle karte hain
- Wallpaper picker — apni photo background bana sakte ho
- Permissions screen — har permission kyun chahiye, samjhaya gaya hai

## Permissions (sirf jo sach me use hoti hain)

| Permission | Kyun |
|---|---|
| Photo Library | Wallpaper choose karne ke liye |
| Location (When In Use) | Weather widget par sheher ka naam |
| Notifications | Optional reminder widget alerts |

Contacts permission **nahi** li gayi, kyunki app contacts use hi nahi karti.

## Mac par kholna aur iPhone par chalana

> .ipa file sirf **Mac + Xcode** par banti hai, kyunki Apple signing wahi hota hai.
> Ye project Linux par banaya gaya hai, isliye yahan .ipa compile nahi ho sakti —
> koi nakli .ipa nahi di gayi hai.

1. Zip kholo, `OriginLauncher.xcodeproj` par double-click karo (Xcode khul jayega).
   - Agar kabhi project regenerate karna ho toh `project.yml` ke saath
     `xcodegen generate` bhi chala sakte ho (optional hai).
2. Left side me **OriginLauncher** target select karo →
   **Signing & Capabilities** tab.
3. **Team** me apni developer Apple ID select karo
   (Xcode → Settings → Accounts me pehle Apple ID add kar lo).
   Apna password kisi ke saath share mat karna — sirf Xcode me khud daalna.
4. **Bundle Identifier** agar error de toh kuch unique kar do,
   jaise `com.govind.originlauncher1`.
5. iPhone 13 ko cable se Mac se jodo, upar device list me apna iPhone chuno,
   phir **Run (▶)** dabao. App iPhone par install ho jayegi.
   - Pehli baar iPhone par: Settings → General → VPN & Device Management me
     apni developer ID ko Trust karna pad sakta hai.

## .ipa banana (Archive)

1. Xcode me device list me **Any iOS Device (arm64)** chuno.
2. Menu: **Product → Archive**.
3. Archive ban jaye toh **Distribute App** → apne use ke hisaab se option chuno:
   - **Development / Ad Hoc**: apne registered devices par lagane ke liye .ipa.
   - **App Store Connect**: TestFlight/App Store ke liye (paid developer account chahiye).
4. Free Apple ID se sign ki hui app aam taur par 7 din me expire ho jaati hai,
   paid Apple Developer account ($99/year) se 1 saal chalti hai.

## Files

```
OriginLauncher.xcodeproj/     Xcode project (seedha khulta hai)
project.yml                   XcodeGen spec (optional)
OriginLauncher/
  OriginLauncherApp.swift     App entry point
  ContentView.swift           Home screen, dock, widgets, folder, toggles
  Models.swift                App list + URL schemes
  PermissionsView.swift       Permission screen + location helper
  Info.plist                  Permissions text + URL schemes list
  Assets.xcassets/            App icon (original) + accent color
preview.html                  Browser me design ka mockup dekhne ke liye
```

## Apne hisaab se badalna

- Apps jodne/hatane ke liye `Models.swift` ki `apps` list badlo.
  Naya app jodo toh uska URL scheme `Info.plist` ki
  `LSApplicationQueriesSchemes` me bhi daalna.
- Icon ka rang/gradient bhi wahi se badalta hai.
- Asli weather chahiye toh kisi weather API (jaise OpenWeather) ki key laakar
  `ContentView.swift` ke weather widget me lagani hogi.


Build note: GitHub Actions workflow se unsigned IPA banti hai (Actions tab > Build unsigned IPA).
