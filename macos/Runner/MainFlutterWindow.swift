import Cocoa
import CoreServices
import FlutterMacOS

var sidebarLoader: SidebarLoader?

class MainFlutterWindow: NSWindow {
	override func awakeFromNib() {
		let flutterViewController = FlutterViewController()
		let windowFrame = self.frame
		self.contentViewController = flutterViewController
		self.setFrame(windowFrame, display: true)
		RegisterGeneratedPlugins(registry: flutterViewController)
		let iconChannel = FlutterMethodChannel(
			name: "tpexplorer/icon",
			binaryMessenger: flutterViewController.engine.binaryMessenger
		)
		iconChannel.setMethodCallHandler { call, result in
			guard call.method == "folder", let path = call.arguments as? String else {
				result(FlutterMethodNotImplemented)
				return
			}
			result(folderIconPng(path: path))
		}
		let sidebarChannel = FlutterMethodChannel(
			name: "tpexplorer/sidebar",
			binaryMessenger: flutterViewController.engine.binaryMessenger
		)
		sidebarChannel.setMethodCallHandler { call, result in
			guard call.method == "load" else {
				result(FlutterMethodNotImplemented)
				return
			}
			let loader = SidebarLoader(result: result)
			sidebarLoader = loader
			loader.start()
		}
		super.awakeFromNib()
	}
}

func folderIconPng(path: String) -> FlutterStandardTypedData? {
	let image = NSWorkspace.shared.icon(forFile: path)
	let side: CGFloat = 32
	image.size = NSSize(width: side, height: side)
	guard let rep = NSBitmapImageRep(
		bitmapDataPlanes: nil,
		pixelsWide: Int(side),
		pixelsHigh: Int(side),
		bitsPerSample: 8,
		samplesPerPixel: 4,
		hasAlpha: true,
		isPlanar: false,
		colorSpaceName: .deviceRGB,
		bytesPerRow: 0,
		bitsPerPixel: 0
	) else {
		return nil
	}
	rep.size = NSSize(width: side, height: side)
	NSGraphicsContext.saveGraphicsState()
	NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
	NSColor.clear.set()
	NSRect(x: 0, y: 0, width: side, height: side).fill()
	image.draw(in: NSRect(x: 0, y: 0, width: side, height: side))
	NSGraphicsContext.restoreGraphicsState()
	guard let png = rep.representation(using: .png, properties: [:]) else {
		return nil
	}
	return FlutterStandardTypedData(bytes: png)
}

final class SidebarLoader {
	let result: FlutterResult
	let favorites: [[String: Any]]

	init(result: @escaping FlutterResult) {
		self.result = result
		self.favorites = favoriteEntries()
	}

	func start() {
		result([
			"favorites": favorites,
			"tags": tagEntries(),
		])
		sidebarLoader = nil
	}
}

func favoriteEntries() -> [[String: Any]] {
	let manager = FileManager.default
	let places: [(FileManager.SearchPathDirectory, FileManager.SearchPathDomainMask)] = [
		(.desktopDirectory, .userDomainMask),
		(.documentDirectory, .userDomainMask),
		(.downloadsDirectory, .userDomainMask),
		(.applicationDirectory, .localDomainMask),
		(.picturesDirectory, .userDomainMask),
		(.musicDirectory, .userDomainMask),
		(.moviesDirectory, .userDomainMask),
	]
	var entries: [[String: Any]] = []
	var seen = Set<String>()
	for (directory, domain) in places {
		guard let url = manager.urls(for: directory, in: domain).first else {
			continue
		}
		appendFavorite(url.path, entries: &entries, seen: &seen, manager: manager)
	}
	for path in userFavoritePaths() {
		appendFavorite(path, entries: &entries, seen: &seen, manager: manager)
	}
	return entries
}

func appendFavorite(_ path: String, entries: inout [[String: Any]], seen: inout Set<String>, manager: FileManager) {
	if !seen.insert(path).inserted {
		return
	}
	var isDirectory: ObjCBool = false
	if !manager.fileExists(atPath: path, isDirectory: &isDirectory) || !isDirectory.boolValue {
		return
	}
	entries.append([
		"name": manager.displayName(atPath: path),
		"path": path,
	])
}

func userFavoritePaths() -> [String] {
	guard let created = LSSharedFileListCreate(nil, kLSSharedFileListFavoriteItems.takeUnretainedValue(), nil) else {
		return []
	}
	let list = created.takeRetainedValue()
	var seed: UInt32 = 0
	guard let snapshot = LSSharedFileListCopySnapshot(list, &seed) else {
		return []
	}
	let items = snapshot.takeRetainedValue() as NSArray
	var paths: [String] = []
	for case let sharedItem as LSSharedFileListItem in items {
		var error: Unmanaged<CFError>?
		guard let resolved = LSSharedFileListItemCopyResolvedURL(sharedItem, 0, &error) else {
			continue
		}
		let url = resolved.takeRetainedValue() as URL
		paths.append(url.path)
	}
	return paths
}

func tagEntries() -> [[String: Any]] {
	guard let created = LSSharedFileListCreate(nil, "com.apple.LSSharedFileList.ProjectsItems" as CFString, nil) else {
		return []
	}
	let list = created.takeRetainedValue()
	var seed: UInt32 = 0
	guard let snapshot = LSSharedFileListCopySnapshot(list, &seed) else {
		return []
	}
	let items = snapshot.takeRetainedValue() as NSArray
	var entries: [[String: Any]] = []
	for case let item as LSSharedFileListItem in items {
		let name = LSSharedFileListItemCopyDisplayName(item).takeRetainedValue() as String
		if name.isEmpty {
			continue
		}
		if let showing = LSSharedFileListItemCopyProperty(item, "kLSSharedTagFileListItemShowing" as CFString)?.takeRetainedValue() as? NSNumber, showing.intValue == 0 {
			continue
		}
		if let hidden = LSSharedFileListItemCopyProperty(item, kLSSharedFileListItemHidden.takeUnretainedValue())?.takeRetainedValue() as? NSNumber, hidden.boolValue {
			continue
		}
		var entry: [String: Any] = ["name": name]
		if let label = LSSharedFileListItemCopyProperty(item, "kLSSharedTagFileListItemLabel" as CFString)?.takeRetainedValue() as? NSNumber, label.intValue > 0 {
			entry["color"] = label.intValue
		}
		entries.append(entry)
	}
	return entries
}
