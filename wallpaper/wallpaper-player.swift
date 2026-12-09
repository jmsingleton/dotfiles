// Video wallpaper for macOS: plays ~/.wallpapers/day.mp4 while the sun is up and
// night.mp4 after sunset (same idea as hypr/.local/bin/hypr-wallpaper on Linux).
// Muted, looped, behind the desktop icons on every screen. Pauses when the screen
// is locked, asleep or the wallpaper is fully covered, to save power.
// Build and install: ./install.sh
import AppKit
import AVFoundation

let lat = 38.35, lon = -122.52  // same as hypr-wallpaper (38.35N, 122.52W)
let dir = (NSHomeDirectory() as NSString).appendingPathComponent(".wallpapers")
let dayURL = URL(fileURLWithPath: "\(dir)/day.mp4")
let nightURL = URL(fileURLWithPath: "\(dir)/night.mp4")

// NOAA solar elevation; "day" when the sun's centre is above -0.833° (sunrise/sunset).
func isDaytime(_ date: Date = Date()) -> Bool {
  let rad = Double.pi / 180
  let jd = date.timeIntervalSince1970 / 86400 + 2440587.5
  let n = jd - 2451545.0
  let L = (280.460 + 0.9856474 * n).truncatingRemainder(dividingBy: 360)
  let g = (357.528 + 0.9856003 * n).truncatingRemainder(dividingBy: 360) * rad
  let lambda = (L + 1.915 * sin(g) + 0.020 * sin(2 * g)) * rad
  let eps = (23.439 - 0.0000004 * n) * rad
  let ra = atan2(cos(eps) * sin(lambda), cos(lambda))
  let dec = asin(sin(eps) * sin(lambda))
  let gmst = (18.697374558 + 24.06570982441908 * n).truncatingRemainder(dividingBy: 24)
  let ha = (gmst * 15 + lon) * rad - ra
  let elev = asin(sin(lat * rad) * sin(dec) + cos(lat * rad) * cos(dec) * cos(ha)) / rad
  return elev > -0.833
}

final class Wall {
  let window: NSWindow
  let player = AVQueuePlayer()
  var looper: AVPlayerLooper?

  init(screen: NSScreen) {
    window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.level = NSWindow.Level(Int(CGWindowLevelForKey(.desktopWindow)))
    window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
    window.ignoresMouseEvents = true
    window.isOpaque = true
    window.backgroundColor = .black
    window.hasShadow = false
    window.isReleasedWhenClosed = false
    let view = NSView(frame: screen.frame)
    view.wantsLayer = true
    let layer = AVPlayerLayer(player: player)
    layer.videoGravity = .resizeAspectFill
    layer.frame = view.bounds
    layer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
    view.layer?.addSublayer(layer)
    window.contentView = view
    window.setFrame(screen.frame, display: true)
    player.isMuted = true
    player.preventsDisplaySleepDuringVideoPlayback = false
    player.automaticallyWaitsToMinimizeStalling = false
    window.orderBack(nil)
  }

  func load(_ url: URL) {
    looper?.disableLooping()
    player.removeAllItems()
    looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
  }
}

final class App: NSObject, NSApplicationDelegate {
  var walls: [Wall] = []
  var current: URL?
  var locked = false, asleep = false

  func applicationDidFinishLaunching(_ n: Notification) {
    rebuild()
    Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in self?.refresh() }

    let nc = NotificationCenter.default, ws = NSWorkspace.shared.notificationCenter
    let dnc = DistributedNotificationCenter.default()
    nc.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in self?.rebuild() }
    nc.addObserver(forName: NSWindow.didChangeOcclusionStateNotification, object: nil, queue: .main) { [weak self] _ in self?.updatePlayback() }
    for (name, value) in [(NSWorkspace.screensDidSleepNotification, true), (NSWorkspace.screensDidWakeNotification, false),
                          (NSWorkspace.willSleepNotification, true), (NSWorkspace.didWakeNotification, false)] {
      ws.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
        self?.asleep = value; if !value { self?.refresh() }; self?.updatePlayback()
      }
    }
    for (name, value) in [("com.apple.screenIsLocked", true), ("com.apple.screenIsUnlocked", false)] {
      dnc.addObserver(forName: .init(name), object: nil, queue: .main) { [weak self] _ in self?.locked = value; self?.updatePlayback() }
    }
  }

  func rebuild() {
    walls.forEach { $0.player.pause(); $0.window.close() }
    walls = NSScreen.screens.map { Wall(screen: $0) }
    current = nil
    refresh()
  }

  func refresh() {
    let want = isDaytime() ? dayURL : nightURL
    guard want != current else { return }
    current = want
    walls.forEach { $0.load(want) }
    updatePlayback()
  }

  func updatePlayback() {
    for w in walls {
      let visible = w.window.occlusionState.contains(.visible)
      if !locked && !asleep && visible { w.player.play() } else { w.player.pause() }
    }
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let delegate = App()
app.delegate = delegate
app.run()
