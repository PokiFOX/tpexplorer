import Cocoa
import FlutterMacOS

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
