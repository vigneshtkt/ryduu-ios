import Foundation

// ─────────────────────────────────────────────────────────────────────────────
// HOW TO SET THE FLAG
//   Xcode → Edit Scheme → Run → Arguments → Environment Variables
//   Key: USE_LOCAL_DATA   Value: true   → loads from Rider/data/fares.json
//   Key: USE_LOCAL_DATA   Value: false  → calls POST /trips/estimate API
//
// Default when flag is absent:
//   DEBUG builds  → true  (local JSON)
//   RELEASE builds → false (API)
// ─────────────────────────────────────────────────────────────────────────────

enum AppConfig {
    static var useLocalData: Bool {
        if let raw = ProcessInfo.processInfo.environment["USE_LOCAL_DATA"] {
            return raw.lowercased() == "true" || raw == "1"
        }
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
}
