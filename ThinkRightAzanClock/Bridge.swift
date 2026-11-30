import UIKit
import WebKit
import Network
import CoreLocation
import UserNotifications

/// Answers the clock page's helper requests (the same ones ClockServer answers on Android/Windows).
final class Bridge: NSObject, WKScriptMessageHandlerWithReply {
    weak var host: ClockViewController?
    /// Same wording the clock page checks for when the reader fails unexpectedly.
    static let readerRetry = "The Windows website reader could not finish this request. It will retry."

    private let monitor = NWPathMonitor()
    private var onWifi = false
    private var onCellular = false   // v1.9.9: Wi-Fi off but on mobile data

    override init() {
        super.init()
        monitor.pathUpdateHandler = { [weak self] path in
            self?.onWifi = path.status == .satisfied && path.usesInterfaceType(.wifi)
            self?.onCellular = path.status == .satisfied && path.usesInterfaceType(.cellular)
        }
        monitor.start(queue: DispatchQueue(label: "clock.network"))
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard let d = message.body as? [String: Any], let path = d["path"] as? String else {
            replyHandler(["status": 400, "type": "text/plain", "body": "Bad request"], nil)
            return
        }
        let method = (d["method"] as? String) ?? "GET"
        let body = (d["body"] as? String) ?? ""
        Task { @MainActor in
            let r = await self.route(path: path, method: method, body: body)
            replyHandler(["status": r.0, "type": r.1, "body": r.2], nil)
        }
    }

    @MainActor
    private func route(path: String, method: String, body: String) async -> (Int, String, String) {
        let comps = URLComponents(string: "http://clock" + path)
        let p = comps?.path ?? path
        var q: [String: String] = [:]
        for item in comps?.queryItems ?? [] { q[item.name] = item.value ?? "" }

        switch p {
        case "/health": return (200, "text/plain", "ThinkRightAzanClock")
        case "/version": return (200, "text/plain", ClockViewController.version)
        case "/exit": return (200, "text/plain", "Stopping")

        case "/read":
            guard let url = q["url"], let host = host else { return (400, "text/plain", "Missing address.") }
            do { return (200, "application/json", try await PageReader.shared.read(url, dateWanted: q["date"], automatic: q["auto"] != nil, host: host)) }
            catch let e as ReaderError { return (502, "text/plain", e.message) }
            catch { return (502, "text/plain", Bridge.readerRetry) }

        case "/ocr":
            guard let url = q["url"] else { return (400, "text/plain", "Missing address.") }
            do { return (200, "application/json", try await PictureReader.read(url, automatic: q["auto"] != nil)) }
            catch let e as ReaderError { return (502, "text/plain", e.message) }
            catch { return (502, "text/plain", "The picture could not be read.") }

        case "/discover":
            do { return (200, "application/json", try await AiSearch.find(city: q["city"] ?? "", country: q["country"] ?? "")) }
            catch let e as ReaderError { return (503, "text/plain", e.message) }
            catch { return (503, "text/plain", "AI search is unavailable. Try again later.") }

        case "/wifi/status":
            let ok = onWifi, cell = onCellular
            return (200, "application/json", "{\"available\":true,\"connected\":\(ok),\"cellular\":\(cell),\"ssid\":\"Wi-Fi\",\"signal\":\"\",\"networks\":[]}")
        case "/wifi/scan", "/wifi/connect":
            return (502, "text/plain", "On \(ClockViewController.deviceName), choose the Wi-Fi network in the Settings app.")
        case "/wifi/settings":
            if let u = URL(string: UIApplication.openSettingsURLString) { _ = await UIApplication.shared.open(u) }
            return (200, "application/json", "{\"ok\":true}")

        case "/speak":
            let lang = q["lang"] == "ar" ? "ar" : (q["lang"] == "ur" ? "ur" : "en")
            do { try Speech.shared.speak(body, lang: lang, voice: q["voice"] ?? ""); return (200, "application/json", "{\"ok\":true}") }
            catch let e as ReaderError { return (503, "text/plain", e.message) }
            catch { return (503, "text/plain", "Could not read aloud.") }
        case "/speak/voices":
            let vl = q["lang"] == "ar" ? "ar" : (q["lang"] == "ur" ? "ur" : "en")
            return (200, "application/json", Speech.shared.voices(lang: vl))
        case "/speak/stop":
            Speech.shared.stop()
            return (200, "text/plain", "Stopped")

        // Prayer-time messages (v1.8.7): the clock page sends the next days' times.
        case "/notify/schedule":
            return (200, "application/json", await PrayerNotifier.schedule(body))

        // Qibla compass (v1.8.6): difference between magnetic north and true north here, in degrees (east = +).
        case "/qibla/declination":
            if let d = await Declination.shared.value() { return (200, "text/plain", String(d)) }
            return (503, "text/plain", "Unavailable")

        // Follow my location (v1.9.2): where the phone is now, so the clock can switch city.
        case "/location":
            if let l = await Where.shared.locate(ask: q["ask"] == "1") {
                return (200, "application/json", "{\"ok\":true,\"lat\":\(l.coordinate.latitude),\"lon\":\(l.coordinate.longitude),\"acc\":\(Int(l.horizontalAccuracy)),\"age\":\(Int(-l.timestamp.timeIntervalSinceNow))}")
            }
            return (200, "application/json", "{\"ok\":false,\"reason\":\"\(Where.shared.reason)\"}")

        default:
            return (404, "text/plain", "Not found.")
        }
    }
}

/// An error whose message is shown to the person using the clock.
struct ReaderError: Error {
    let message: String
    init(_ message: String) { self.message = message }
}

/// Works out how far magnetic north is from true north at this place (v1.8.6), so the Qibla
/// compass points to the real Qibla. iPhone/iPad give true north only with the location allowed.
final class Declination: NSObject, CLLocationManagerDelegate {
    static let shared = Declination()
    private let lm = CLLocationManager()
    private var waiters: [CheckedContinuation<Double?, Never>] = []
    private var cached: Double?

    override init() {
        super.init()
        lm.delegate = self
        lm.headingFilter = 1
        lm.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    @MainActor
    func value() async -> Double? {
        if let c = cached { return c }
        guard CLLocationManager.headingAvailable() else { return nil }
        return await withCheckedContinuation { (cont: CheckedContinuation<Double?, Never>) in
            waiters.append(cont)
            if waiters.count == 1 {
                start()
                DispatchQueue.main.asyncAfter(deadline: .now() + 12) { [weak self] in self?.finish(nil) }
            }
        }
    }

    private func start() {
        switch lm.authorizationStatus {
        case .notDetermined: lm.requestWhenInUseAuthorization()
        case .denied, .restricted: finish(nil); return
        default: break
        }
        lm.startUpdatingLocation()
        lm.startUpdatingHeading()
    }

    private func finish(_ v: Double?) {
        if let v = v { cached = v }
        guard !waiters.isEmpty else { return }
        let w = waiters
        waiters = []
        lm.stopUpdatingHeading()
        lm.stopUpdatingLocation()
        for c in w { c.resume(returning: v) }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            let s = self.lm.authorizationStatus
            if s == .denied || s == .restricted { self.finish(nil) }
            else if s == .authorizedWhenInUse || s == .authorizedAlways {
                self.lm.startUpdatingLocation()
                self.lm.startUpdatingHeading()
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let t = newHeading.trueHeading, m = newHeading.magneticHeading
        guard t >= 0 else { return }          // no true north yet (location not ready)
        var d = t - m
        if d > 180 { d -= 360 }
        if d < -180 { d += 360 }
        DispatchQueue.main.async { self.finish(d) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}

/// Where the phone is (v1.9.2), for "Follow my location automatically".
final class Where: NSObject, CLLocationManagerDelegate {
    static let shared = Where()
    private let lm = CLLocationManager()
    private var waiters: [CheckedContinuation<CLLocation?, Never>] = []
    private(set) var reason = "unknown"

    override init() {
        super.init()
        lm.delegate = self
        lm.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    @MainActor
    func locate(ask: Bool) async -> CLLocation? {
        switch lm.authorizationStatus {
        case .denied, .restricted: reason = "permission"; return nil
        case .notDetermined:
            if !ask { reason = "permission"; return nil }
        default: break
        }
        if let l = lm.location, -l.timestamp.timeIntervalSinceNow < 900 { return l }
        return await withCheckedContinuation { (cont: CheckedContinuation<CLLocation?, Never>) in
            waiters.append(cont)
            if waiters.count == 1 {
                if lm.authorizationStatus == .notDetermined { lm.requestWhenInUseAuthorization() } else { lm.requestLocation() }
                DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in
                    guard let self = self else { return }
                    self.reason = "timeout"; self.finish(self.lm.location)
                }
            }
        }
    }

    private func finish(_ l: CLLocation?) {
        guard !waiters.isEmpty else { return }
        let w = waiters
        waiters = []
        for c in w { c.resume(returning: l) }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            let s = self.lm.authorizationStatus
            if s == .denied || s == .restricted { self.reason = "permission"; self.finish(nil) }
            else if s == .authorizedWhenInUse || s == .authorizedAlways, !self.waiters.isEmpty { self.lm.requestLocation() }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        DispatchQueue.main.async { self.finish(locations.last) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async { self.reason = "unavailable"; self.finish(nil) }
    }
}

/// Prayer-time messages (v1.8.7): a message at Fajr, Zuhr and Maghrib (and Imsak in Ramadan),
/// even when the clock is closed. Message only - the phone's normal notification tone, no Azan.
enum PrayerNotifier {
    @MainActor
    static func schedule(_ json: String) async -> String {
        let center = UNUserNotificationCenter.current()
        guard let data = json.data(using: .utf8),
              let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return "{\"ok\":false}" }
        let on = (obj["on"] as? Bool) ?? false
        let pending = await center.pendingNotificationRequests()
        let old = pending.map { $0.identifier }.filter { $0.hasPrefix("prayer-") }
        center.removePendingNotificationRequests(withIdentifiers: old)
        guard on else { return "{\"ok\":true,\"set\":0}" }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        if !granted { return "{\"ok\":false,\"denied\":true}" }
        let items = (obj["items"] as? [[String: Any]]) ?? []
        let now = Date().timeIntervalSince1970
        var n = 0
        for it in items {
            if n >= 60 { break }
            guard let at = (it["at"] as? NSNumber)?.doubleValue else { continue }
            let secs = at / 1000 - now
            if secs <= 1 { continue }
            let content = UNMutableNotificationContent()
            content.title = (it["title"] as? String) ?? "Prayer time"
            content.body = (it["body"] as? String) ?? ""
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: secs, repeats: false)
            let request = UNNotificationRequest(identifier: "prayer-\(n)", content: content, trigger: trigger)
            do { try await center.add(request); n += 1 } catch { }
        }
        return "{\"ok\":true,\"set\":\(n)}"
    }
}
