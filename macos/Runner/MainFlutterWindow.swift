import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var folderAccess: FolderAccessChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    self.setContentSize(NSSize(width: 460, height: 700))
    self.contentMinSize = NSSize(width: 360, height: 480)
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    folderAccess = FolderAccessChannel(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Keeps access to the save folder picked by the user. The sandbox drops that access on exit unless
/// it is stored as a security-scoped bookmark.
final class FolderAccessChannel {
  private let channel: FlutterMethodChannel
  private var openFolder: URL?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "aircopy/folder_access", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: FlutterResult) {
    guard let argument = call.arguments as? String else {
      result(FlutterError(code: "invalid_argument", message: nil, details: nil))
      return
    }
    do {
      switch call.method {
      case "createBookmark":
        result(try createBookmark(path: argument))
      case "openBookmark":
        result(try openBookmark(argument))
      case "reveal":
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: argument)])
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      result(FlutterError(code: "no_access", message: error.localizedDescription, details: nil))
    }
  }

  private func createBookmark(path: String) throws -> String {
    try URL(fileURLWithPath: path, isDirectory: true)
      .bookmarkData(options: .withSecurityScope)
      .base64EncodedString()
  }

  private func openBookmark(_ bookmark: String) throws -> String? {
    guard let data = Data(base64Encoded: bookmark) else {
      return nil
    }
    var isStale = false
    let url = try URL(
      resolvingBookmarkData: data,
      options: .withSecurityScope,
      bookmarkDataIsStale: &isStale
    )
    guard url.startAccessingSecurityScopedResource() else {
      return nil
    }
    openFolder?.stopAccessingSecurityScopedResource()
    openFolder = url
    return url.path
  }
}
