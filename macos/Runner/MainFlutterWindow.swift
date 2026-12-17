import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    MacOSAccessChannel.register(with: flutterViewController, window: self)

    super.awakeFromNib()
  }
}

private final class MacOSAccessChannel {
  private static let channelName = "bookmark_manager/macos_access"

  static func register(with controller: FlutterViewController, window: NSWindow) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: controller.engine.binaryMessenger
    )
    channel.setMethodCallHandler { [weak window] call, result in
      switch call.method {
      case "openFilesAndFoldersSettings":
        result(openPrivacySettings(pane: "Privacy_FilesAndFolders"))

      case "openFullDiskAccessSettings":
        result(openPrivacySettings(pane: "Privacy_AllFiles"))

      case "revealAppInFinder":
        DispatchQueue.main.async {
          NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
          result(true)
        }

      case "getAppBundlePath":
        result(Bundle.main.bundleURL.path)

      case "pickChromeFolderOrFile":
        let args = call.arguments as? [String: Any]
        presentChromePicker(
          window: window,
          initialDirectory: args?["initialDirectory"] as? String,
          title: args?["title"] as? String,
          message: args?["message"] as? String,
          result: result
        )

      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func openPrivacySettings(pane: String) -> Bool {
    let candidates = [
      "x-apple.systempreferences:com.apple.preference.security?\(pane)",
      "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?\(pane)",
      "x-apple.systempreferences:com.apple.preference.security",
    ]
    for raw in candidates {
      if let url = URL(string: raw), NSWorkspace.shared.open(url) {
        return true
      }
    }
    return false
  }

  private static func presentChromePicker(
    window: NSWindow?,
    initialDirectory: String?,
    title: String?,
    message: String?,
    result: @escaping FlutterResult
  ) {
    DispatchQueue.main.async {
      let panel = NSOpenPanel()
      panel.canChooseDirectories = true
      panel.canChooseFiles = true
      panel.allowsMultipleSelection = false
      panel.showsHiddenFiles = true
      panel.treatsFilePackagesAsDirectories = false

      if let title, !title.isEmpty {
        panel.title = title
      }
      if let message, !message.isEmpty {
        panel.message = message
      }
      if let initialURL = resolveInitialDirectoryURL(initialDirectory) {
        panel.directoryURL = initialURL
      }

      let completion: (NSApplication.ModalResponse) -> Void = { response in
        guard response == .OK, let url = panel.url else {
          result(nil)
          return
        }
        let isDirectory =
          (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
        result([
          "path": url.path,
          "isDirectory": isDirectory,
        ])
      }

      if let hostWindow = window, hostWindow.isVisible {
        panel.beginSheetModal(for: hostWindow, completionHandler: completion)
      } else {
        completion(panel.runModal())
      }
    }
  }

  private static func resolveInitialDirectoryURL(_ preferred: String?) -> URL? {
    let fm = FileManager.default
    let home = fm.homeDirectoryForCurrentUser.path
    let appSupport = (home as NSString).appendingPathComponent("Library/Application Support")
    let chromeDir = (appSupport as NSString).appendingPathComponent("Google/Chrome")
    let libraryDir = (home as NSString).appendingPathComponent("Library")

    var candidates: [String] = []
    if let preferred, !preferred.isEmpty {
      candidates.append(preferred)
    }
    candidates.append(contentsOf: [chromeDir, appSupport, libraryDir, home])

    for path in candidates {
      var isDir: ObjCBool = false
      if fm.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue {
        return URL(fileURLWithPath: path, isDirectory: true)
      }
    }
    return nil
  }
}
