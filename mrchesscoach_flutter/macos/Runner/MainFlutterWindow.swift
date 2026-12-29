import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    // Palette.onyx, so that the start does not flash.
    let onyx = NSColor(srgbRed: 0.043, green: 0.039, blue: 0.035, alpha: 1)
    flutterViewController.backgroundColor = onyx
    self.backgroundColor = onyx
    self.contentViewController = flutterViewController

    self.title = "Mr. Chess Coach"
    self.contentMinSize = NSSize(width: 360, height: 600)
    // The first time wide, with the board beside the coach; later as it was.
    let available = NSScreen.main?.visibleFrame.size ?? NSSize(width: 1280, height: 900)
    self.setContentSize(
      NSSize(width: min(1220, available.width - 60), height: min(840, available.height - 60)))
    self.center()
    self.setFrameAutosaveName("Main")

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
