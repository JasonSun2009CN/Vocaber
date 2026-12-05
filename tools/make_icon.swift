#!/usr/bin/env swift
import AppKit
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let output = "Vocaber/Assets.xcassets/AppIcon.appiconset/AppIcon.png"

func color(_ value: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(
        red: CGFloat((value >> 16) & 0xFF) / 255,
        green: CGFloat((value >> 8) & 0xFF) / 255,
        blue: CGFloat(value & 0xFF) / 255,
        alpha: alpha
    )
}

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let context = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
) else {
    fatalError("Could not create context")
}

let bounds = CGRect(x: 0, y: 0, width: size, height: size)

context.setFillColor(color(0x312E81))
context.fill(bounds)

let background = CGGradient(
    colorsSpace: colorSpace,
    colors: [color(0x312E81), color(0x4F46E5)] as CFArray,
    locations: [0, 1]
)!
context.drawLinearGradient(
    background,
    start: CGPoint(x: 0, y: 0),
    end: CGPoint(x: CGFloat(size) * 0.9, y: CGFloat(size)),
    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
)

let glow = CGGradient(
    colorsSpace: colorSpace,
    colors: [color(0xFFFFFF, alpha: 0.16), color(0xFFFFFF, alpha: 0)] as CFArray,
    locations: [0, 1]
)!
context.drawRadialGradient(
    glow,
    startCenter: CGPoint(x: 360, y: 760),
    startRadius: 0,
    endCenter: CGPoint(x: 360, y: 760),
    endRadius: 560,
    options: []
)

let baseFont = NSFont.systemFont(ofSize: 560, weight: .bold)
let descriptor = baseFont.fontDescriptor.withDesign(.serif) ?? baseFont.fontDescriptor
let nsFont = NSFont(descriptor: descriptor, size: 560) ?? baseFont
let font = CTFontCreateWithName(nsFont.fontName as CFString, 560, nil)

let attributes: [CFString: Any] = [
    kCTFontAttributeName: font,
    kCTForegroundColorAttributeName: color(0xFAF8F2)
]
let attributed = CFAttributedStringCreate(nil, "V" as CFString, attributes as CFDictionary)!
let line = CTLineCreateWithAttributedString(attributed)
let textBounds = CTLineGetBoundsWithOptions(line, .useOpticalBounds)
context.textPosition = CGPoint(
    x: (CGFloat(size) - textBounds.width) / 2 - textBounds.minX,
    y: (CGFloat(size) - textBounds.height) / 2 - textBounds.minY - 4
)
CTLineDraw(line, context)

context.setFillColor(color(0x22C55E))
context.fillEllipse(in: CGRect(x: 716, y: 714, width: 74, height: 74))

context.setFillColor(color(0xFAF8F2, alpha: 0.22))
context.fill(CGRect(x: bounds.midX - 80, y: 214, width: 160, height: 8))

guard let image = context.makeImage() else {
    fatalError("Could not create image")
}
guard let destination = CGImageDestinationCreateWithURL(
    URL(fileURLWithPath: output) as CFURL,
    UTType.png.identifier as CFString,
    1,
    nil
) else {
    fatalError("Could not create destination")
}
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else {
    fatalError("Could not write PNG")
}
print("Wrote \(output)")
