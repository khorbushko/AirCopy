// Run from the project root: swift assets/icon/render_macos.swift
import AppKit

let source = NSImage(contentsOfFile: "assets/icon/app_icon_macos.svg")!
let output = "macos/Runner/Assets.xcassets/AppIcon.appiconset"

for size in [16, 32, 64, 128, 256, 512, 1024] {
  let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
  let context = NSGraphicsContext.current!.cgContext
  context.interpolationQuality = .high
  let scale = CGFloat(size) / 1024
  // CoreGraphics ignores SVG filters, so the shadow is added here.
  context.setShadow(
    offset: CGSize(width: 0, height: -10 * scale), blur: 24 * scale,
    color: NSColor.black.withAlphaComponent(0.3).cgColor)
  context.beginTransparencyLayer(auxiliaryInfo: nil)
  source.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
  context.endTransparencyLayer()
  context.flush()
  let png = bitmap.representation(using: .png, properties: [:])!
  try! png.write(to: URL(fileURLWithPath: "\(output)/app_icon_\(size).png"))
}
