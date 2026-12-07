// Raptor Wallpaper: shows the Raptor blueprint (index.html, bundled in the app) as a live desktop wallpaper on every
// screen, behind the desktop icons. It keeps the sheet clear of the menu bar, Dock, third-party taskbars and desktop widgets, drops its frame
// rate on battery, and stops drawing while the desktop is covered, the screen is asleep or locked.
// Menu-bar icon: colour, stars, glow, battery, reload, quit.
import AppKit
import WebKit
import IOKit.ps

final class Wallpaper: NSObject, WKNavigationDelegate {
    let screen: NSScreen
    let window: NSWindow
    let web: WKWebView
    var loaded = false
    var lastInsets = ""
    var onLoad: (Wallpaper) -> Void = { _ in }

    init(screen: NSScreen, page: URL) {
        self.screen = screen
        window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        window.ignoresMouseEvents = true
        window.backgroundColor = .black
        window.isReleasedWhenClosed = false
        window.hasShadow = false
        web = WKWebView(frame: NSRect(origin: .zero, size: screen.frame.size), configuration: WKWebViewConfiguration())
        super.init()
        web.autoresizingMask = [.width, .height]
        web.setValue(false, forKey: "drawsBackground")
        // the app pauses the page itself (wpPause); stop WebKit suspending it too, which delays the restart when the desktop shows
        let occSel = NSSelectorFromString("_setWindowOcclusionDetectionEnabled:")
        if let m = class_getInstanceMethod(WKWebView.self, occSel) {
            typealias SetBool = @convention(c) (AnyObject, Selector, Bool) -> Void
            unsafeBitCast(method_getImplementation(m), to: SetBool.self)(web, occSel, false)
        }
        web.navigationDelegate = self
        web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        window.contentView = web
        window.setFrame(screen.frame, display: true)
        window.orderBack(nil)
    }

    var paused: Bool? = nil   // what the page was last told, so repeated checks send nothing
    func setPaused(_ on: Bool) { guard loaded, paused != on else { return }; paused = on; run("window.wpPause && wpPause(\(on))") }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { loaded = true; paused = nil; lastInsets = ""; pushInsets(); onLoad(self) }
    func run(_ js: String) { if loaded { web.evaluateJavaScript(js, completionHandler: nil) } }

    /// Space the page should keep clear: menu bar, Dock, third-party taskbars, and desktop widgets.
    func pushInsets() {
        guard loaded else { return }
        let f = screen.frame, v = screen.visibleFrame
        var top = f.maxY - v.maxY, bottom = v.minY - f.minY
        let left = v.minX - f.minX, right = f.maxX - v.maxX
        for r in barRects() where r.intersects(f) {   // floating docks and taskbars along the bottom or top edge
            if r.midY < f.midY { bottom = max(bottom, r.maxY - f.minY + 8) } else { top = max(top, f.maxY - r.minY + 8) }
        }
        let ws = widgetRects().filter { $0.intersects(f) }.map { r in String(format: "[%.0f,%.0f,%.0f,%.0f]", r.minX - f.minX, f.maxY - r.maxY, r.width, r.height) }.joined(separator: ",")
        let js = String(format: "window.wpSetInsets && wpSetInsets({top:%.0f,bottom:%.0f,left:%.0f,right:%.0f,widgets:[%@]})", top, bottom, left, right, ws)
        if js != lastInsets { lastInsets = js; web.evaluateJavaScript(js, completionHandler: nil) }
    }
}

/// Bars from other apps hugging the bottom or top screen edge (custom docks, taskbars), in AppKit screen coordinates.
/// An app may draw a larger transparent window round its bar (shadow, hover area); the tightest one per edge wins.
func barRects() -> [NSRect] {
    guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]],
          let mainH = NSScreen.screens.first?.frame.height else { return [] }
    let skip: Set<String> = ["Window Server", "Dock", "Raptor Wallpaper", "RaptorWallpaper", "Control Centre", "Control Center", "Notification Centre", "Notification Center", "SystemUIServer", "Spotlight"]
    var best: [String: NSRect] = [:]
    for w in list {
        guard let owner = w[kCGWindowOwnerName as String] as? String, !skip.contains(owner),
              let layer = w[kCGWindowLayer as String] as? Int, layer > 0, layer < 1000,
              let alpha = w[kCGWindowAlpha as String] as? Double, alpha > 0.01,
              let b = w[kCGWindowBounds as String] as? [String: Any],
              let cg = CGRect(dictionaryRepresentation: b as CFDictionary) else { continue }
        let r = NSRect(x: cg.minX, y: mainH - cg.maxY, width: cg.width, height: cg.height)
        guard let scr = NSScreen.screens.first(where: { $0.frame.intersects(r) }) else { continue }
        let f = scr.frame
        guard r.width > f.width * 0.4, r.height < 160 else { continue }
        let atBottom = r.minY - f.minY < 40, atTop = f.maxY - r.maxY < 40 && r.minY > f.midY
        guard atBottom || atTop else { continue }
        let key = owner + (atBottom ? "b" : "t") + "\(f.minX)"
        if let old = best[key], old.height <= r.height { continue }
        best[key] = r
    }
    return Array(best.values)
}

/// Desktop widgets, in AppKit screen coordinates.
func widgetRects() -> [NSRect] {
    guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]],
          let mainH = NSScreen.screens.first?.frame.height else { return [] }
    var out: [NSRect] = []
    for w in list {
        guard let owner = w[kCGWindowOwnerName as String] as? String, owner.hasPrefix("Notification Cent"),
              let layer = w[kCGWindowLayer as String] as? Int, layer < 0,
              let alpha = w[kCGWindowAlpha as String] as? Double, alpha > 0.01,
              let b = w[kCGWindowBounds as String] as? [String: Any],
              let r = CGRect(dictionaryRepresentation: b as CFDictionary) else { continue }
        out.append(NSRect(x: r.minX, y: mainH - r.maxY, width: r.width, height: r.height))
    }
    return out
}

/// Settings, remembered between launches and sent to the page as they change.
enum Settings {
    static let exhausts: [(String, String)] = [("real", "Realistic"), ("plasma", "Plasma Knots"), ("jet", "Sharp Jet"), ("glow", "Luminous"), ("ribbons", "Ribbons"), ("rings", "Rings")]
    static let palettes: [(String, String)] = [("colour", "White"), ("mono", "Monochrome"), ("amber", "Amber"), ("green", "Green Phosphor")]
    static let starLevels: [(Double, String)] = [(1.0, "Natural"), (1.8, "Bright"), (2.6, "Brilliant"), (3.8, "Radiant")]
    static var values: [String: Any] {
        get { UserDefaults.standard.dictionary(forKey: "settings") ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: "settings") }
    }
    static func set(_ k: String, _ v: Any) { var d = values; d[k] = v; values = d }
    static var thrust: String { values["thrust"] as? String ?? "real" }
    static var palette: String { values["palette"] as? String ?? "colour" }
    static var stars: Bool { values["stars"] as? Bool ?? true }
    static var glow: Bool { values["glow"] as? Bool ?? true }
    static var starGain: Double { values["starGain"] as? Double ?? 1.8 }
    static var battery: String { values["battery"] as? String ?? "auto" }
    static func js(_ d: [String: Any]) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: d)) ?? Data("{}".utf8)
        return "window.wpSet && wpSet(" + String(decoding: data, as: UTF8.self) + ")"
    }
    static var all: [String: Any] { ["thrust": thrust, "palette": palette, "stars": stars, "glow": glow, "starGain": starGain] }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var walls: [Wallpaper] = []
    var statusItem: NSStatusItem?
    var lastPower = "", asleep = false
    var items: [String: [NSMenuItem]] = [:]

    var page: URL {
        if let u = Bundle.main.url(forResource: "index", withExtension: "html") { return u }
        return URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().appendingPathComponent("index.html")
    }

    /// "ac" (60 fps), "battery" (30 fps) or "saver" (24 fps).
    var powerMode: String {
        switch Settings.battery {
        case "quality": return "ac"
        case "saver": return "saver"
        default:
            if ProcessInfo.processInfo.isLowPowerModeEnabled { return "saver" }
            let snap = IOPSCopyPowerSourcesInfo().takeRetainedValue()
            let src = IOPSGetProvidingPowerSourceType(snap)?.takeUnretainedValue() as String? ?? kIOPMACPowerKey
            return src == kIOPMACPowerKey ? "ac" : "battery"
        }
    }
    func pushPower(force: Bool = false) {
        let p = powerMode
        if force || p != lastPower { lastPower = p; walls.forEach { $0.run("window.wpSet && wpSet({power:'\(p)'})") } }
    }
    var anyVisible: Bool { walls.contains { $0.window.occlusionState.contains(.visible) } }
    func syncPause() { let on = asleep || !anyVisible; walls.forEach { $0.setPaused(on) } }

    func applicationDidFinishLaunching(_ note: Notification) {
        build()
        NotificationCenter.default.addObserver(self, selector: #selector(rebuild), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.pushPower(); self.syncPause()
            if self.anyVisible { self.walls.forEach { $0.pushInsets() } }
        }
        NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { [weak self] _ in self?.pushPower() }
        let ws = NSWorkspace.shared.notificationCenter, dn = DistributedNotificationCenter.default()
        for n in [NSWorkspace.screensDidSleepNotification, NSWorkspace.sessionDidResignActiveNotification] { ws.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in self?.asleep = true; self?.syncPause() } }
        for n in [NSWorkspace.screensDidWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] { ws.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in self?.asleep = false; self?.syncPause() } }
        for n in ["com.apple.screenIsLocked", "com.apple.screensaver.didstart"] { dn.addObserver(forName: .init(n), object: nil, queue: .main) { [weak self] _ in self?.asleep = true; self?.syncPause() } }
        for n in ["com.apple.screenIsUnlocked", "com.apple.screensaver.didstop"] { dn.addObserver(forName: .init(n), object: nil, queue: .main) { [weak self] _ in self?.asleep = false; self?.syncPause() } }
        // occlusion notices can lag the change; these events often reveal the desktop, so check at once and again as animations settle
        for n in [NSWorkspace.didActivateApplicationNotification, NSWorkspace.didHideApplicationNotification, NSWorkspace.didUnhideApplicationNotification,
                  NSWorkspace.didTerminateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification] {
            ws.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in
                for d in [0.0, 0.12, 0.35, 0.8] { DispatchQueue.main.asyncAfter(deadline: .now() + d) { self?.syncPause() } }
            }
        }
        NotificationCenter.default.addObserver(forName: NSWindow.didChangeOcclusionStateNotification, object: nil, queue: .main) { [weak self] n in
            guard let self = self, let w = n.object as? NSWindow, self.walls.contains(where: { $0.window === w }) else { return }
            self.syncPause()
        }
        buildMenu()
    }

    func buildMenu() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "flame", accessibilityDescription: "Raptor Wallpaper")
        let menu = NSMenu()
        func sub(_ title: String, _ key: String, _ opts: [(Any, String)]) {
            let m = NSMenu(); m.autoenablesItems = false
            for (v, t) in opts { let i = NSMenuItem(title: t, action: #selector(pick(_:)), keyEquivalent: ""); i.representedObject = [key, v]; i.target = self; m.addItem(i); items[key, default: []].append(i) }
            let root = NSMenuItem(title: title, action: nil, keyEquivalent: ""); root.submenu = m; menu.addItem(root)
        }
        sub("Colour", "palette", Settings.palettes.map { ($0.0, $0.1) })
        sub("Star Brightness", "starGain", Settings.starLevels.map { ($0.0, $0.1) })
        sub("Battery", "battery", [("auto", "Automatic"), ("quality", "Best Quality"), ("saver", "Battery Saver")])
        for (k, t) in [("stars", "Stars"), ("glow", "Glow")] {
            let i = NSMenuItem(title: t, action: #selector(toggle(_:)), keyEquivalent: ""); i.representedObject = k; i.target = self; menu.addItem(i); items[k] = [i]
        }
        menu.addItem(.separator())
        let reload = NSMenuItem(title: "Reload Wallpaper", action: #selector(rebuild), keyEquivalent: "r"); reload.target = self; menu.addItem(reload)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Raptor Wallpaper", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
        statusItem = item
        updateChecks()
    }

    func updateChecks() {
        let cur: [String: Any] = ["thrust": Settings.thrust, "palette": Settings.palette, "starGain": Settings.starGain, "battery": Settings.battery]
        for (key, list) in items {
            for i in list {
                if let pair = i.representedObject as? [Any], pair.count == 2 {
                    i.state = "\(pair[1])" == "\(cur[key] ?? "")" ? .on : .off
                } else { i.state = (key == "stars" ? Settings.stars : Settings.glow) ? .on : .off }
            }
        }
    }
    @objc func pick(_ sender: NSMenuItem) {
        guard let pair = sender.representedObject as? [Any], let key = pair[0] as? String else { return }
        Settings.set(key, pair[1])
        if key == "battery" { pushPower(force: true) } else { let js = Settings.js([key: pair[1]]); walls.forEach { $0.run(js) } }
        updateChecks()
    }
    @objc func toggle(_ sender: NSMenuItem) {
        guard let k = sender.representedObject as? String else { return }
        let v = !(k == "stars" ? Settings.stars : Settings.glow); Settings.set(k, v)
        let js = Settings.js([k: v]); walls.forEach { $0.run(js) }; updateChecks()
    }
    @objc func rebuild() { build() }

    func build() {
        walls.forEach { $0.window.orderOut(nil) }
        walls.removeAll()
        for s in NSScreen.screens {
            let w = Wallpaper(screen: s, page: page)
            w.onLoad = { [weak self] w in
                guard let self = self else { return }
                w.run(Settings.js(Settings.all)); w.run("window.wpSet && wpSet({power:'\(self.powerMode)'})"); self.syncPause()
            }
            walls.append(w)
        }
    }
}

// only ever one copy
let me = ProcessInfo.processInfo.processIdentifier
if NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "io.github.talkspan.raptorwallpaper").contains(where: { $0.processIdentifier != me && !$0.isTerminated }) { exit(0) }
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
